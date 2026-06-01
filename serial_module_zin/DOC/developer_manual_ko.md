# `serial_module` 개발자 매뉴얼 (Korean)

이 문서는 `ap_modules` 프로젝트 내의 시리얼 통신 핵심 모듈인 `serial_module`의 사용 방법을 안내하는 개발자용 매뉴얼입니다. 모듈 초기화부터 실제 장비 연결, `serial_device.dart`에서 제공하는 세부 데이터 송수신 함수 활용법까지 포함합니다.

---

## 1. 모듈 가져오기 (Import)

프로젝트 내에서 시리얼 모듈 및 관련 클래스를 참조하려면 아래와 같이 import 합니다.

```dart
import 'package:ap_modules/serial_module/serial_module.dart';
```

이 경로는 `SerialManager`, `SerialConfig`, `SerialDevice`, `ScaleType` 등 코어 기능에 필요한 모든 클래스를 내보냅니다.

---

## 2. 기본 설정 및 장비 등록 (`SerialManager`, `SerialConfig`)

시스템에서 다수의 시리얼 장치를 효율적으로 관리하기 위해 싱글톤 클래스인 `SerialManager`를 사용합니다.

### 2.1 SerialConfig 생성
장비를 등록하기 전, 통신 포트 이름과 기타 설정값(Baud Rate, Data Bits 등)을 가진 `SerialConfig` 객체를 생성합니다.

```dart
final config = SerialConfig(
  portName: 'COM3', // 사용할 연결 포트 (예: COM3, /dev/ttyUSB0)
  baudRate: 9600,   // 보레이트 (기본: 9600)
  dataBits: 8,      // 데이터 비트 (기본: 8)
  stopBits: 1,      // 정지 비트 (기본: 1)
  parity: 0,        // 패리티 (0: None, 1: Odd, 2: Even, 3: Mark, 4: Space)
  readTimeout: 10000,
  writeTimeout: 10000,
  retryCount: 3,
  retryDelay: 100,
);
```

### 2.2 장비 등록 (`registerDevice`)
생성한 Config 객체를 매니저에 고유한 `deviceId`(일반적으로 문자열)와 함께 등록합니다. 만약 동일한 ID가 시스템상 이미 등록되어 있다면, 구동 중인 포트를 닫고 새 설정으로 갱신하게 됩니다. 

*(주의: 등록 행위 자체로 포트가 열리지는 않습니다.)*

```dart
String deviceId = 'my_battery_device';
await SerialManager().registerDevice(deviceId, config);
```

### 2.3 매니저 제거 및 전체 닫기
특정 장치 제어를 멈출 때는 매니저에서 삭제합니다. 이 과정에서 열려있던 포트가 자동으로 닫힙니다.
앱 종료 시에는 자원 누수를 막기 위해 `disposeAll()`을 호출합니다.

```dart
// 단일 디바이스 등록 해제 (내부적으로 close() 실행됨)
await SerialManager().unregisterDevice('my_battery_device');

// 등록된 모든 장비 해제 및 초기화
await SerialManager().disposeAll();
```

---

## 3. 포트 오픈 및 해제 (`SerialDevice` 핵심 관리)

디바이스를 등록하면 매니저를 통해 `SerialDevice` 인스턴스를 가져와 포트를 여닫을 수 있습니다.

### 3.1 `open()`: 포트 연결
직접 포트를 여는 로직입니다. 오류 발생 시 Exception(`SerialPort.lastError`)이 리턴됩니다.

```dart
final device = SerialManager().getDevice('my_battery_device');

if (device != null) {
  try {
    await device.open();
    print('포트 오픈 성공!');
  } catch (e) {
    print('포트 오픈 실패: $e');
  }
}
```

### 3.2 `close()`: 포트 닫기 및 스트림 자원 반환
수동으로 해당 장치의 포트를 닫을 때 사용합니다. `SerialManager`의 `unregisterDevice()`를 사용하면 굳이 독립적으로 호출할 필요는 없습니다.

```dart
await device?.close();
```

### 3.3 `isOpen`: 상태 확인
포트가 현재 열려 있는지 여부를 Boolean으로 반환하는 Getter 속성입니다.

```dart
if (device!.isOpen) {
  // 열려있는 경우 통신 진행
}
```

---

## 4. 로우레벨 데이터 송수신 (`serial_device.dart`)

장치 특정 프로토콜에 의존하지 않는 원시(Raw) 바이트 통신을 위한 함수들입니다.

### 4.1 수신 (Rx) - `receivedDataStream`
`package:flutter_libserialport` 내부의 SerialPortReader를 통해 들어오는 수신 바이트(Uint8List) 스트림입니다.

```dart
final subscription = device!.receivedDataStream.listen((Uint8List data) {
  print('수신 데이터 바이트: $data');
});

// 필요 시 구독 취소 
// subscription.cancel();
```

### 4.2 송신 (Tx) - `write(Uint8List data)`
Raw 바이트 패킷을 장치로 보냅니다. 포트가 열려있지 않으면 Exception이 발생합니다.

```dart
Uint8List packet = Uint8List.fromList([0x01, 0x02, 0x03]);
await device!.write(packet);
```

### 4.3 동기식 응답 요청 대기 - `sendCommand(Uint8List command, {int? timeout, int? retries})`
명령어를 전송(`write()`)하고, 그 이후에 수신되는 응답 데이터를 수집 및 기다렸다가 반환하는 로우레벨 함수입니다. 설정된 Timeout 초과 시 `TimeoutException`이 발생하며 설정된 횟수만큼 재시도(Retry) 합니다.

```dart
try {
  Uint8List response = await device!.sendCommand(
    Uint8List.fromList([0x05, 0x01]),
    timeout: 500, // 오버라이드 500ms
    retries: 3
  );
  print('응답 받음: $response');
} catch (e) {
  print('명령 재시도 초과 후 실패: $e');
}
```

---

## 5. 하이레벨 특수 목적 프로토콜 함수 (`serial_device.dart`)

현재 프로젝트에서 지원되는 주요 산업 장치 제어용으로 `SerialDevice` 클래스에 내장된 편의 기능(High-level API)들입니다. 

### 5.1 배터리 레벨 읽기:`getBatteryLevel`
특정 포맷(`STX` + `A` + Volt + `B` + Level(3) + `C` + `ETX`)을 분석하여 배터리 퍼센트(%)를 즉시 추출합니다.

```dart
// timeout 인자 제공 (기본값: 100ms)
try {
  int level = await device!.getBatteryLevel(timeout: 200);
  print('현재 배터리 잔량: $level%');
} catch (e) {
  print('배터리 읽기 오류/타임아웃 $e');
}
```

### 5.2 전압 읽기: `getVoltageLevel`
모드버스 RTU (0x04 Read Input Registers) 프로토콜을 이용해 특정 기준에 맞춰 변환된 0~100% 비율 전압을 반환합니다.

```dart
// minVoltage: 0%로 간주할 최소 전압
// maxVoltage: 100%로 간주할 최대 전압
try {
  int percent = await device!.getVoltageLevel(48.0, 54.0, timeout: 300);
  print('배터리 전압 퍼센트: $percent%');
} catch (e) {
  // 모드버스 응답 지연 등
}
```

### 5.3 저울 (CAS/ACOM) 값 읽기: `getWeight`
선택한 저울 타입을 기준으로 내부적으로 각 장비에 맞는 고유 패킷을 요청하고 응답 파싱 후 더블형(double) 무게(kg 기준)를 리턴합니다.

```dart
try {
  // ScaleType: ScaleType.CAS 또는 ScaleType.ACOM
  double weight = await device!.getWeight(ScaleType.CAS, slaveId: 1, timeout: 500);
  print('측정된 무게: ${weight}kg'); 
  // 그램(g) 환산 시 weight * 1000
} catch (e) {
  // 처리 에러
}
```

### 5.4 전광판 (Sign LED) 문자열 및 옵션 제어
이 함수들은 특정 응답(Response)을 대기하지 않고 일방적으로 TX 출력만 내보냅니다. 응답 예외처리가 필요하지 않으나 쓰기 과정 문제 시 Exception이 발생할 수 있습니다. `pID`는 전광판 고유 번호(단일/그룹 가능)입니다.

*   `setSgnMValue`: 영/숫자 문자열 표시 변경
*   `setSgnMDot`: 점(Dot) 위치 변경
*   `setSgnMFlash`: 플래시 패턴(위치) 설정 변경

```dart
await device!.setSgnMValue('1', 'HELLO');
await device!.setSgnMDot('1', '3'); // 세그먼트 포지션 3에 Dot 표시
await device!.setSgnMFlash('1', '2'); // 2번째 포지션 플래시 온
```

### 5.5 커튼 센서(Modbus) 상태 일괄 읽기: `getCurtainSensor`
커튼 모듈 여러 개의 ON/OFF 비트를 하나의 배열 형태로 수집합니다. Modbus (0x03, 0x04)를 활용합니다. 

```dart
try {
  // parameter: (기능코드, 레지스터 시작주소, 읽을 레지스터 수, slaveId, timeout)
  // 1 레지스터당 16개의 상태(비트)가 반환됩니다. count: 8이면 총 128개의 bool 배열 리턴.
  List<bool> sensorValues = await device!.getCurtainSensor(3, 0, 8, slaveId: 1);
  
  if (sensorValues.isNotEmpty) {
    if (sensorValues[0]) print('0번 센서 감지됨 (ON)');
  }
} catch (e) {
  print('커튼 센서 상태 가져오기 실패: $e');
}
```

---
*본 문서는 `ap_modules` 개발자를 위한 문서로 모듈 수정 및 프로토콜 갱신 시 지속적으로 업데이트됩니다.*
