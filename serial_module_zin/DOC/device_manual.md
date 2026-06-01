# 기기 통신 프로토콜 및 모듈 사용 매뉴얼

이 매뉴얼은 `ap_modules` 프로젝트에서 지원하는 각 장치별(배터리, 전압, 저울, 전광판, 커튼 센서) 통신 프로토콜 사양과 Flutter 앱 내에서의 모듈 사용법 및 예제를 다룹니다.

---

## 1. Battery (배터리 레벨 모니터링)

배터리 상태를 모니터링하기 위한 모듈입니다. 에뮬레이터에서는 배터리 레벨(%)을 3자리 문자열로 응답합니다.

### 1.1 프로토콜 사양 (에뮬레이터 기준)
*   **Request (요청)**: (코드상 구체적인 요청 전문은 별도 정의없이 폴링/연결 후 응답 대기 구조)
*   **Response (응답)**:
    *   포맷: `STX(0x02)` + `'A'(0x41)` + `[Voltage Placeholder 5 bytes]` + `'B'(0x42)` + `Level(3 bytes)` + `'C'(0x43)` + `ETX(0x03)`
    *   예시 (배터리 50%일 때): `02 41 00 00 00 00 00 42 30 35 30 43 03` (`30 35 30`은 아스키 코드 '0', '5', '0')

### 1.2 모듈 사용 방법
**위젯: `BatteryControlWidget`**
*   **기능**: 'Get Battery Level' 버튼을 눌러 현재 배터리 잔량을 읽어오고 UI에 표시합니다.
*   **사용 예제**:
```dart
BatteryControlWidget(
  deviceId: 'device_id_here',
  logCallback: (msg) => print(msg),
)
```
내부 로직에서 `SerialManager().getDevice(deviceId).getBatteryLevel()`을 호출하여 값을 받아옵니다.

---

## 2. Voltage (전압 레벨 모니터링)

Modbus RTU 프로토콜(Input Register 읽기)을 사용하여 전압을 읽어옵니다.

### 2.1 프로토콜 사양 (Modbus Read Input Registers - 0x04)
*   **Request (요청)**:
    *   포맷: `SlaveID(1 byte)` + `Func(0x04)` + `StartAddrHi(1 byte)` + `StartAddrLo(1 byte)` + `CountHi(1 byte)` + `CountLo(1 byte)` + `CRC(2 bytes)`
*   **Response (응답)**:
    *   포맷: `SlaveID(1 byte)` + `Func(0x04)` + `ByteCount(1 byte, 예:0x02)` + `DataHi(1 byte)` + `DataLo(1 byte)` + `CRC(2 bytes)`
    *   데이터 처리: `Data` 값은 (전압 * 100) 형태입니다. (예: 48.0V -> 4800)

### 2.2 모듈 사용 방법
**위젯: `VoltageControlWidget`**
*   **기능**: 기준이 되는 최소(Min), 최대(Max) 전압값을 입력 후 버튼을 눌러 현재 측정된 전압 기반의 퍼센티지(%)를 가져옵니다.
*   **사용 예제**:
```dart
VoltageControlWidget(
  deviceId: 'device_id_here',
  logCallback: (msg) => print(msg),
)
```
내부적으로 `device.getVoltageLevel(min, max)`을 호출하여 변환된 퍼센트 값을 구합니다.

---

## 3. Scale (저울 계경 - CAS/ACOM)

산업용 저울과 통신하는 모듈로 CAS 및 ACOM 프로토콜을 지원합니다.

### 3.1 프로토콜 사양 (에뮬레이터 응답 기준)
*   **ACOM 프로토콜**
    *   **Request**: `0x11` (체크 명령어 포함)
    *   **Response**: `SOH(0x01)` + `ID(2 bytes)` + `Sign(0x20 등)` + `Weight(6 bytes)` + `Separator(0x00)` + `EOT(0x04)`
*   **CAS 프로토콜**
    *   **Request**: `STX(0x02)` + `ID` + `RCWT(0x52,0x43,0x57,0x54)` + `ETX(0x03)`
    *   **Response**: `STX(0x02)` + `ID(2 bytes)` + `RCWT(4 bytes)` + `State(4 bytes)` + `Sign(1 byte)` + `Weight(7 bytes)` + `Unit('KG' 2 bytes)` + `ETX(0x03)`

### 3.2 모듈 사용 방법
**위젯: `ScaleControlWidget`**
*   **기능**: Slave ID와 프로토콜 종류(CAS/ACOM)를 선택하고 무게 값을 읽어옵니다.
*   **사용 예제**:
```dart
ScaleControlWidget(
  deviceId: 'device_id_here',
  logCallback: (msg) => print(msg),
)
```
내부적으로 `device.getWeight(ScaleType, slaveId: int)`을 호출하여 무게(kg)를 받아오고, UI에는 그램(g) 단위로 환산하여 표시합니다.

---

## 4. Sign LED (전광판 제어)

특정 아이디를 가진 전광판에 문자열을 표시하거나, 점(Dot) 위치, 혹은 깜빡임(Flash)을 제어합니다.

### 4.1 프로토콜 사양 (Device 기능 메서드 기반)
*   **명령어**:
    *   문자열 표시: ID, 값(영문/숫자 등)을 조합하여 송신
    *   Dot 표시: 입력된 위치 값에 따라 Dot 활성화 명령 송신
    *   Flash 설정: 입력된 위치 값에 따라 Flash 활성화 명령 송신

### 4.2 모듈 사용 방법
**위젯: `SignControlWidget`**
*   **기능**: ID, 표시할 문자(Value), 그리고 포지션(Pos) 값을 입력받고, 해당하는 버튼(Set Val, Set Dot, Set Flash)을 눌러 제어합니다.
*   **사용 예제**:
```dart
SignControlWidget(
  deviceId: 'device_id_here',
  logCallback: (msg) => print(msg),
)
```
각 버튼은 `device.setSgnMValue()`, `device.setSgnMDot()`, `device.setSgnMFlash()`를 각각 호출합니다.

---

## 5. Curtain Sensor (커튼 장치 - Modbus)

다수의 커튼을 제어/감지하는 장치로 Modbus 프로토콜을 활용합니다.

### 5.1 프로토콜 사양 (Modbus Read - 0x03/0x04)
*   **Request (요청)**:
    *   포맷: `SlaveID(1 byte)` + `Func(0x03 또는 0x04)` + `StartAddrHi(1 byte)` + `StartAddrLo(1 byte)` + `CountHi(1 byte)` + `CountLo(1 byte)` + `CRC(2 bytes)`
*   **Response (응답)**:
    *   포맷: `SlaveID(1 byte)` + `Func` + `ByteCount(1 byte)` + `Data(요청한 Count * 2 bytes)` + `CRC(2 bytes)`
    *   데이터 처리: 한 레지스터(2 bytes)당 16개의 센서 비트를 포함. (Hi 바이트 8개, Lo 바이트 8개)

### 5.2 모듈 사용 방법
**위젯: `CurtainControlWidget`**
*   **기능**: Slave ID, 기능 코드(Func), 시작 주소(Start), 수량(Cnt)을 입력하고 `Get` 버튼을 누르면, 연결된 센서 상태 배열(bool)을 가져와 화면에 녹색(On)/회색(Off) 타일로 시각화합니다.
*   **사용 예제**:
```dart
CurtainControlWidget(
  deviceId: 'device_id_here',
  logCallback: (msg) => print(msg),
)
```
내부적으로 `device.getCurtainSensor(funcCode, startAddr, count, slaveId: slaveId)`를 호출하여 결과를 수신합니다. 상태는 `uiState['curtain_values']`를 통해 유지보수됩니다.

---
*본 문서는 AP 모듈 기반 통신 위젯 분리(리팩토링) 작업을 수행하며 작성된 내용입니다. 기능 변경에 따라 최신 상태로 갱신됩니다.*
