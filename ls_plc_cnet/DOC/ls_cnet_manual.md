# LS PLC CNET 통신 라이브러리 개발자 매뉴얼

이 문서는 LS XGT PLC 장비와 `flutter_libserialport`를 활용하여 CNET 통신(시리얼)을 수행하기 위한 라이브러리 구조 및 사용법을 설명합니다.

## 1. 개요 및 구조
본 라이브러리는 Flutter 환경에서 LS산전 PLC와 시리얼 통신을 통해 메모리 변수값을 읽고 쓸 수 있도록 지원합니다.

전체 구조는 `lib/ls_plc_cnet/ls_plc_cnet.dart` 하나를 임포트하면 모든 기능을 사용할 수 있도록 통합(Export)되어 있습니다.

```dart
import 'package:my_app_name/ls_plc_cnet/ls_plc_cnet.dart'; // 프로젝트 상황에 맞게 경로 지정
```

### 1-1. 주요 구성 파일 (ls_plc_cnet 폴더 내)
- **`ls_plc_cnet.dart`**: 라이브러리 전체를 외부로 내보내는(Export) 최상위 통합 파일
- **`ls_plc_serial_service.dart`**: 포트 열기/닫기, 시리얼 데이터 Read/Write, 응답 대기 및 Raw 전문 전송 로직 담당 (`LsPlcSerialService`)
- **`cnet_build_helper.dart`**: 개별 쓰기/읽기(rSS, wSS) 및 연속 쓰기/읽기(rSB, wSB) 명령 송신용 전문(Payload) 문자열 자동 생성기 (`CnetBuildHelper`)
- **`cnet_utils.dart`**: ENQ, ACK 등 제어문자 상수 정의 및 BCC(Block Check Character) 생성 헬퍼
- **`ls_cnet_protocol.dart`**: 완성된 Payload를 기반으로 [ENQ + Payload + EOT + BCC] 프레임을 만드는 로직 제공 (`LsCnetProtocol.buildRawRequest`)

---

## 2. 사용법 (Usage)

### 2-1. 통신 서비스 초기화 및 포트 열기
`LsPlcSerialService`는 싱글톤(Singleton) 패턴으로 구현되어 있어 앱 전역에서 하나의 인스턴스만 유지됩니다. `init()` 메서드로 설정을 한 후 `open()` 메서드로 포트를 엽니다.

```dart
// 1. 서비스 인스턴스 획득 및 초기 설정 (포트명과 통신속도 지정)
LsPlcSerialService plcService = LsPlcSerialService();
plcService.init(
  portName: 'COM3',
  baudRate: 19200,
);

// 2. 포트 열기
bool isOpen = plcService.open();
if (isOpen) {
  print("연결 성공!");
}
```

### 2-2. 전문 페이로드(Payload) 생성
직접 전문을 조립하는 방식을 탈피하여, `CnetBuildHelper` 클래스의 메서드를 호출하면 CNET 스펙에 맞는 Payload가 자동 생성됩니다.

#### 개별 블록 읽기 (`rSS`)
여러 개의 개별 변수를 동시에 조회합니다 (최대 16블록).
```dart
int station = 1; // 국번 (0~31 등)
List<String> variables = ["%MW100", "%MW101"];

// 출력: 01rSS0206%MW10006%MW101
String payload = CnetBuildHelper.buildRss(station, variables);
```

#### 개별 블록 쓰기 (`wSS`)
여러 개의 변수에 각각 원하는 값(Hex)을 씁니다.
```dart
List<String> variables = ["%MW100", "%MW101"];
List<String> dataHexes = ["1234", "ABCD"];

// 출력: 01wSS0206%MW100123406%MW101ABCD
String payload = CnetBuildHelper.buildWss(station, variables, dataHexes);
```

#### 연속 블록 읽기 (`rSB`)
지정한 변수부터 연속된 여러 개(Word 등)의 영역을 한 번에 읽습니다.
```dart
String variable = "%MW100";
int count = 5; // 5개 연속 읽기

// 출력: 01rSB06%MW10005
String payload = CnetBuildHelper.buildRsb(station, variable, count);
```

#### 연속 블록 쓰기 (`wSB`)
지정한 변수부터 연속된 여러 영역에 값을 한 번에 씁니다.
```dart
String variable = "%MW100";
int count = 2;
String dataHex = "12345678"; // 1234, 5678 2개 Word 데이터 연속

// 출력: 01wSB06%MW1000212345678
String payload = CnetBuildHelper.buildWsb(station, variable, count, dataHex);
```

### 2-3. 전문 송신 및 응답 받기
생성한 payload 문자열을 시리얼 서비스의 `sendRawPacket(payload)`에 전달하여 전송합니다. 내부적으로 `ls_cnet_protocol.dart`를 통해 `ENQ`와 `BCC`를 자동으로 덧붙여(Framing) 발송하고 응답을 대기합니다.

```dart
try {
   String? response = await plcService.sendRawPacket(payload);
   
   if (response != null) {
      print("정상 응답 수신: $response");
      // 필요시 응답 전문에서 데이터를 파싱하여 화면에 표시
   } else {
      print("통신 시간 초과 또는 NAK 응답 발생");
   }
} catch (e) {
   print("에러 발생: $e");
}
```

### 2-4. 통신 종료
작업이 모두 끝난 후에는 포트를 닫아줍니다.
```dart
plcService.close();
```

---

## 3. 유지 및 확장 안내
본 라이브러리는 UI와 완벽하게 분리되어 설계되었습니다. 
- 새로운 커스텀 명령이나 모니터링 실행 명령(`X`) 등을 추가할 경우, `CnetBuildHelper`에 메서드를 추가하고 연동하면 됩니다.
- 시리얼 통신 관련 타임아웃 튜닝이나 예외 처리는 `LsPlcSerialService`에서 관리합니다.
