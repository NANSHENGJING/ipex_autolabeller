# PYRAON DPC — DPCW 프로젝트 문서 V1.2

> **버전:** V1.2 (Windows 전용 빌드)
> **최종 업데이트:** 2026-03-27
> **플랫폼:** Windows 전용
> **역할:** 창고 디지털 피킹 카트(DPC) 애플리케이션

---

## 목차

1. [프로젝트 개요](#1-프로젝트-개요)
2. [개발 명령어](#2-개발-명령어)
3. [디렉터리 구조](#3-디렉터리-구조)
4. [아키텍처 개요](#4-아키텍처-개요)
5. [주요 모듈](#5-주요-모듈)
   - 5.1 [PI 모듈 (Picking Indicator)](#51-pi-모듈-picking-indicator)
   - 5.2 [BCU 모듈 (Branch Control Unit)](#52-bcu-모듈-branch-control-unit)
   - 5.3 [레거시 PI 서비스](#53-레거시-pi-서비스)
6. [상태 관리 (Provider)](#6-상태-관리-provider)
7. [데이터베이스](#7-데이터베이스)
8. [하드웨어 통합](#8-하드웨어-통합)
9. [API 통신](#9-api-통신)
10. [로컬라이제이션](#10-로컬라이제이션)
11. [보안](#11-보안)
12. [의존성 (pubspec.yaml)](#12-의존성-pubspecyaml)
13. [Windows 플랫폼 구성](#13-windows-플랫폼-구성)
14. [데이터 흐름](#14-데이터-흐름)
15. [로깅](#15-로깅)
16. [개발 워크플로](#16-개발-워크플로)
17. [트러블슈팅](#17-트러블슈팅)
18. [제거된 컴포넌트 (V1.1)](#18-제거된-컴포넌트-v11)

---

## 1. 프로젝트 개요

**PYRAON DPC M**은 창고 피킹 작업을 위한 Flutter 기반 디지털 피킹 카트(Digital Picking Cart) 애플리케이션입니다.

**V1.1부터 Windows 전용 빌드**로 전환하여 Android/iOS 관련 코드를 완전히 제거했습니다.

### 주요 기능

- Windows 창고 피킹 UI (전체화면, 가로 고정)
- 하드웨어 연동: 시리얼 바코드 스캐너 (2채널), 피킹 인디케이터(PI) 디스플레이
- BCU(Branch Control Unit)를 통한 다중 PI 장치 라우팅
- 오프라인 우선(Offline-First) 아키텍처 + 10초 주기 백그라운드 동기화
- 4개 언어 지원 (한국어, 영어, 중국어, 일본어)
- OS 보안 저장소(flutter_secure_storage) 기반 설정 저장
- 앱 자동 업데이트 확인 (Windows EXE)
- 시작 사운드 (Netflix 징글)
- TTS (Text-to-Speech) 음성 안내

---

## 2. 개발 명령어

### 빌드 및 실행

```bash
# 디버그 실행 (Windows)
flutter run -d windows

# 릴리즈 빌드 (Windows EXE)
flutter build windows --release

# 빌드 초기화
flutter clean

# 의존성 설치
flutter pub get
```

### 코드 품질

```bash
# 정적 분석
flutter analyze

# 코드 포맷
dart format .

# 테스트 실행
flutter test

# 앱 아이콘 생성 (assets/icon/app_icon.png 기반)
flutter pub run flutter_launcher_icons
```

### 데이터베이스

DB 파일 위치: `%APPDATA%\Roaming\<앱ID>\local_database.db` (AppSupportDirectory)

개발 중 DB 초기화: DB 파일 삭제 후 재시작, 또는 `Biz.deleteTableJobInfo()` 호출.

---

## 3. 디렉터리 구조

```
lib/
├── main.dart                          # 앱 진입점, 창 설정, Provider 초기화
│
├── controllers/
│   ├── biz.dart                       # 비즈니스 로직 코디네이터 (40+ 메서드)
│   └── searchResult_controller_dpc_m.dart  # HTTP API 컨트롤러
│
├── models/
│   ├── api_response.dart              # 제네릭 API 응답 래퍼 (Status enum)
│   ├── comm_rslt.dart                 # 통신 결과 모델
│   └── searchResult2.dart            # 동적 Map 기반 응답 모델
│
├── provider/
│   ├── screen_size.dart               # 반응형 UI 스케일링 (기준: 1280×800)
│   ├── identifier_provider.dart       # 피킹 작업 컨텍스트 상태
│   ├── basic_info.dart                # 앱 설정 및 로케일 상태
│   └── data_provider.dart             # API 응답 캐시 상태
│
├── repositories/
│   └── data_repository.dart           # 데이터 접근 추상화 계층
│
├── extensions/
│   └── map_list_extenstion.dart       # Map/List 확장 메서드
│
├── pi/                                # ★ Picking Indicator 모듈
│   ├── PI_PROTOCOL.md                 # PI 이진 프로토콜 문서
│   ├── pi_module_guide.md             # PI 모듈 통합 가이드
│   ├── controllers/
│   │   └── indicator_controller.dart  # 고수준 PI 명령 API
│   ├── models/
│   │   └── picking_indicator_model.dart  # PiCommand, PiButtonType enum 등
│   └── services/picking_indicator/
│       ├── global_picking_indicator.dart      # 글로벌 싱글톤
│       ├── picking_indicator_service.dart     # 재시도/타임아웃 관리
│       ├── protocol/picking_indicator_protocol.dart  # 이진 프로토콜 인코딩
│       └── transport/
│           ├── picking_indicator_transport.dart    # 추상 인터페이스
│           └── desktop_serial_transport.dart       # Windows 시리얼 전송
│
├── bcu/                               # ★ Branch Control Unit 모듈
│   ├── BCU_PROTOCOL.md                # BCU 프로토콜 문서
│   ├── bcu_module_guide.md            # BCU 모듈 통합 가이드
│   ├── controllers/
│   │   └── bcu_controller.dart        # 고수준 BCU 명령 API
│   ├── models/
│   │   └── bcu_model.dart             # BcuCommand enum, BcuStatus 모델
│   └── services/bcu/
│       ├── global_bcu.dart            # 글로벌 싱글톤
│       ├── bcu_service.dart           # BCU 통신 핵심 로직
│       ├── protocol/bcu_protocol.dart # BCU 헤더 포함 패킷 생성
│       └── transport/
│           ├── bcu_transport.dart     # 추상 인터페이스
│           └── desktop_serial_transport.dart  # Windows 시리얼 전송
│
├── util/
│   ├── service/
│   │   ├── common_port_service.dart        # 시리얼 서비스 공통 인터페이스
│   │   ├── device_service.dart             # 디바이스 식별
│   │   ├── picking_indicator.dart          # 레거시 PI 구현체 (직접 프로토콜)
│   │   ├── picking_indicator_status.dart   # PI 상태 모델
│   │   ├── serial_port_base.dart           # 시리얼 포트 기반 구현
│   │   ├── serial_port_service.dart        # Windows 시리얼 통신 (스캐너용)
│   │   └── settings_service.dart           # 설정 서비스
│   ├── localdb/
│   │   ├── database_helper.dart            # SQLite 싱글톤 (Windows FFI 전용)
│   │   └── queries.dart                    # SQL 쿼리 문자열
│   ├── component/
│   │   ├── blob_img_display.dart
│   │   ├── constrained_screen.dart
│   │   ├── dataset_grid.dart
│   │   ├── menu_button.dart
│   │   └── text_field_with_label.dart
│   ├── encrypted_preferences.dart          # OS 보안 저장소 기반 설정 저장 (flutter_secure_storage)
│   ├── crypt_util.dart                     # 암호화 유틸리티
│   ├── json_util.dart                      # JSON 파싱 헬퍼
│   ├── clip_board_util.dart                # 클립보드 유틸리티
│   ├── logger.dart                         # 파일 기반 로깅 (Documents 폴더)
│   └── text_util.dart                      # 텍스트 유틸리티
│
├── views/
│   ├── view_0001.dart                      # 로그인/설정 화면
│   ├── view_0002.dart                      # 메인 피킹 화면 (탭 구조)
│   ├── dialogs/
│   │   ├── configuration_dialog.dart       # 앱 설정 다이얼로그
│   │   ├── language_dialog.dart            # 언어 선택
│   │   ├── message_dialog.dart             # 메시지/알림
│   │   ├── peripheral_device_analyze_dialog.dart  # 장치 진단
│   │   ├── peripheral_device_dialog.dart   # 장치 관리
│   │   ├── peripheral_dialog.dart          # PI 주변기기 설정
│   │   ├── peripheral_scanner_dialog.dart  # 스캐너 포트 설정
│   │   └── rest_dialog.dart                # 휴식 인터벌 다이얼로그
│   └── inner_views/
│       ├── inner_0001.dart                 # 셀 피킹 워크플로 (45KB)
│       ├── inner_0002.dart                 # 아이템 분류 (16KB)
│       └── inner_0003.dart                 # 추가 워크플로 (30KB)
│
└── l10n/
    ├── app_localizations.dart              # 로컬라이제이션 기반 클래스
    ├── app_localizations_ko.dart           # 한국어 (기본값)
    ├── app_localizations_en.dart           # 영어
    ├── app_localizations_zh.dart           # 중국어 (간체)
    ├── app_localizations_ja.dart           # 일본어
    └── generated/                          # 자동 생성 파일
```

---

## 4. 아키텍처 개요

### 레이어 구조

```
┌─────────────────────────────────────────────────┐
│               Views (UI Layer)                  │
│   view_0001 · view_0002 · dialogs · inner_views │
└────────────────────┬────────────────────────────┘
                     │ Provider (상태 변화 반응)
┌────────────────────▼────────────────────────────┐
│             State Management                    │
│  ScreenSize · IdentifierProvider                │
│  BasicInfo · DataProvider                       │
└────────────────────┬────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────┐
│          Business Logic (Biz)                   │
│  biz.dart · searchResult_controller             │
└────────┬──────────────────────┬─────────────────┘
         │                      │
┌────────▼──────┐        ┌──────▼───────────────  ┐
│  Local DB     │        │   HTTP API             │
│  SQLite (FFI) │        │  (서버 동기화)          │
└───────────────┘        └────────────────────────┘
         │
┌────────▼────────────────────────────────────────┐
│          Hardware Services (Windows)            │
│  SerialPortService (스캐너 × 2)                 │
│  PI Module · BCU Module (인디케이터)            │
└─────────────────────────────────────────────────┘
```

### 핵심 패턴

#### Provider 상태 관리

앱 시작 시 `MultiProvider`로 5개의 Provider 초기화:

| Provider | 역할 |
|----------|------|
| `ScreenSize` | 반응형 스케일링 (기준 1280×800) |
| `IdentifierProvider` | 현재 피킹 작업 컨텍스트 |
| `BasicInfo` | 앱 설정 + 로케일 |
| `SerialPortService` | Windows 시리얼 스캐너 스트림 |
| `DataProvider` | API 응답 상태 캐시 |

#### 오프라인 우선 아키텍처

- 모든 피킹 작업을 SQLite `JOB_INFO` 테이블에 로컬 저장
- 10초 Timer로 백그라운드 동기화 (`_startWindowsTask`)
- 업로드 상태: `N` (신규) → `P` (대기) → `Y` (완료) → 삭제

#### 스트림 기반 실시간 업데이트

```dart
// 스캐너 데이터 수신 패턴
StreamBuilder<String>(
  stream: serialPortService.scannedDataStream,
  builder: (context, snapshot) {
    if (snapshot.hasData) { /* 바코드 처리 */ }
  },
)
```

---

## 5. 주요 모듈

### 5.1 PI 모듈 (Picking Indicator)

`lib/pi/` — 모듈화된 피킹 인디케이터 구현. Windows 시리얼 전송만 지원.

#### 구조

```
lib/pi/
├── controllers/indicator_controller.dart    # 고수준 API
├── models/picking_indicator_model.dart      # 데이터 모델
└── services/picking_indicator/
    ├── global_picking_indicator.dart        # 글로벌 싱글톤
    ├── picking_indicator_service.dart       # 재시도/타임아웃 관리
    ├── protocol/picking_indicator_protocol.dart  # 패킷 인코딩
    └── transport/
        ├── picking_indicator_transport.dart  # 추상 인터페이스
        └── desktop_serial_transport.dart     # Windows 시리얼 전송
```

> **V1.1:** `android_usb_transport.dart` 제거됨. `desktop_serial_transport.dart`만 사용.

#### 데이터 모델

```dart
enum PiCommand {
  f(70),      // Fill — 고정 수량 표시
  v(86),      // Void — 단품불량 처리
  s(83),      // Stock — 재고 표시
  wUpper(87), // Write Upper
  wLower(119),// Write Lower
  x(88),      // Sensor mode
  q(81),      // Query status
  r(82),      // Read data
  e(69),      // End/Off
}

enum PiButtonType { redOn, redFlash, greenOn, greenFlash, none }

class PickingIndicatorStatus {
  bool isEnd;
  bool isFull;
  bool isSensorDetection;
  String data;
}
```

#### IndicatorController 주요 메서드

| 메서드 | 설명 |
|--------|------|
| `indicatorOn(piId, command, flash, green, red, data)` | 인디케이터 켜기 |
| `indicatorFlash(piId)` | 점멸 |
| `indicatorOff(piId)` | 끄기 |
| `indicatorIsEnd(piId)` | 피킹 완료 확인 |
| `indicatorData(piId, data)` | 데이터 표시 |
| `classifyIndicatorOn(piId, ...)` | 분류 인디케이터 켜기 |

#### PI 이진 프로토콜

```
프레임 구조:
[STX(0x02)][PI_ID_H][PI_ID_L][CMD][DATA...][ETX(0x03)][CRC16_H][CRC16_L]

데이터 타입 1 (F, V, S):  [SHELF:1B][QTY:1B][ATTR:1B][DATA:6B]
데이터 타입 2 (W, w, X):  [SHELF:1B][LEN_HEX:1B][ATTR:1B][DATA:가변]
데이터 타입 3 (Q, R, E):  데이터 없음

응답:
  ACK(0x06) = 성공
  NAK(0x15) = 실패

설정: 115200 baud, 8N1
재시도: 3회, 500ms 타임아웃
CRC: CCITT-16 (다항식 0x1021)
```

> 상세 프로토콜: `lib/pi/PI_PROTOCOL.md`

---

### 5.2 BCU 모듈 (Branch Control Unit)

`lib/bcu/` — 다중 PI 장치 라우팅. PI 명령에 BCU 헤더를 추가하여 단일 포트로 여러 PI 제어.

#### 구조

```
lib/bcu/
├── controllers/bcu_controller.dart       # 고수준 API
├── models/bcu_model.dart                 # BcuCommand, BcuStatus
└── services/bcu/
    ├── global_bcu.dart                   # 글로벌 싱글톤
    ├── bcu_service.dart                  # BCU 통신 코어
    ├── protocol/bcu_protocol.dart        # BCU 헤더 패킷 생성
    └── transport/
        ├── bcu_transport.dart            # 추상 인터페이스
        └── desktop_serial_transport.dart # Windows 시리얼 전송
```

> **V1.1:** `android_usb_transport.dart` 제거됨.

#### BCU 프로토콜

```
명령 패킷 (데이터 포함):
  [STX][BCUID_H][BCUID_L]['P'][PI_ID_H][PI_ID_L][CMD][DATA][ETX][CRC16]

조회 패킷:
  [STX][BCUID_H][BCUID_L][CMD][PI_ID_H][PI_ID_L][ETX][CRC16]

응답 (간단):
  [ACK|NAK][BCUID_H][BCUID_L][PI_ID_H][PI_ID_L]

응답 (데이터):
  [STX][BCUID_H][BCUID_L][PI_ID_H][PI_ID_L][CMD][DATA][ETX][CRC16]
```

> 상세 프로토콜: `lib/bcu/BCU_PROTOCOL.md`

---

### 5.3 레거시 PI 서비스

`lib/util/service/picking_indicator.dart` — 직접 프로토콜 구현체 (레거시).

> 새 개발에는 `lib/pi/` 모듈화 구조 사용 권장.

---

## 6. 상태 관리 (Provider)

### ScreenSize

```dart
// 기준 해상도 1280×800 대비 현재 화면 비율 제공
double scaleX = currentWidth / 1280;
double scaleY = currentHeight / 800;
```

### IdentifierProvider

현재 피킹 작업 컨텍스트를 전역 상태로 관리:

```dart
String plantCd;    // 공장 코드
String wrkDt;      // 작업일
String waveNo;     // 웨이브 번호
String woNo;       // 작업 지시 번호
String locNo;      // 로케이션 번호
String prdCd;      // 제품 코드
String prdLotNo;   // 제품 LOT 번호
String prodNm;     // 제품명
```

### BasicInfo

앱 전역 설정 관리:

```dart
bool useIndicator;       // PI 사용 여부
String indicatorPort;    // PI 포트 이름
String lang;             // 'KOR' | 'ENU' | 'CHN' | 'JPN'
Locale locale;           // Flutter Locale
String plant;            // 공장 코드 (로그인 후 설정)
String id;               // 사용자 ID
```

저장 키 (`EncryptedPreferences`):

| 키 | 설명 |
|----|------|
| `plantCd` | 회사/공장 ID |
| `dpcName` | DPC 장치 이름 |
| `urlText` | 서버 API Base URL |
| `usePI` | PI 사용 여부 |
| `useScanner`, `useScanner2` | 스캐너 1/2 사용 여부 |
| `scannerPortKey`, `scannerPortKey2` | 스캐너 포트 이름 |
| `indicatorPortKey` | PI 포트 이름 |
| `useBcu` | BCU 사용 여부 |
| `bcuPortKey` | BCU 포트 이름 |
| `cellQty` | 셀 수량 |

### DataProvider

```dart
ApiResponse<List<Map<String, dynamic>>> itemsResponse;

Future<void> checkUpdate(plantCd, userId, lang, sysCd);
Future<void> selectCellMapping(langCd, plantCd, dpcName, userId);
```

---

## 7. 데이터베이스

### SQLite 구현 (Windows 전용)

```dart
// database_helper.dart - V1.1 단순화된 initDatabase()
Future<Database> initDatabase() async {
  sqfliteFfiInit();                         // Windows FFI 초기화
  databaseFactory = databaseFactoryFfi;    // FFI 팩토리 설정
  final directory = await getApplicationSupportDirectory();
  final path = join(directory.path, 'local_database.db');
  return await openDatabase(path, version: 1, ...);
}
```

> **V1.1:** 모바일/웹 분기 제거. `sqflite_common_ffi`만 사용.

### JOB_INFO 테이블 스키마

```sql
CREATE TABLE JOB_INFO (
  CMPY_ID    TEXT,   -- 회사 ID
  CNTR_ID    TEXT,   -- 컨테이너 ID
  OPRN_DT    TEXT,   -- 운영일
  TNNO       TEXT,   -- 거래 번호
  WO_NO      TEXT,   -- 작업 지시 번호
  JOB_NO     TEXT,   -- 작업 번호
  RSDC_NO    TEXT,   -- 잔류 번호
  CLL_NO     TEXT,   -- 셀 번호
  LOC        TEXT,   -- 로케이션
  PRD_CD     TEXT,   -- 제품 코드
  PRD_LOT_NO TEXT,   -- 제품 LOT 번호
  PRD_NM     TEXT,   -- 제품명
  PRD_BRCD   TEXT,   -- 제품 바코드
  DRC_QTY    TEXT,   -- 지시 수량
  PIKG_QTY   TEXT,   -- 피킹 수량
  OOS_QTY    TEXT,   -- 품절 수량
  FCLTS_ID   TEXT,   -- 설비 ID (DPC 이름)
  USER_ID    TEXT,   -- 사용자 ID
  PRIMARY KEY (CMPY_ID, OPRN_DT, WO_NO, RSDC_NO)
)
```

### 업로드 상태 흐름

```
N (신규) → P (업로드 대기) → Y (업로드 완료) → 삭제
```

### DatabaseHelper 주요 메서드

| 메서드 | 설명 |
|--------|------|
| `insertJobInfo(...)` | 작업 데이터 삽입 |
| `selectPickInfo(plantCd, wrkDt, dpcName)` | 피킹 작업 조회 |
| `selectCellMapping(plantCd, wrkDt, dpcName)` | 셀 매핑 조회 |
| `updatePickInfo(...)` | 피킹 수량 업데이트 |
| `selectUploadList()` | 업로드 대기 목록 조회 |
| `changeStatusUploadList(before, after)` | 업로드 상태 변경 |
| `deleteCellMapping(...)` | 셀 매핑 삭제 |
| `deleteTableJobInfo()` | 전체 데이터 삭제 |
| `hasNotUploadedData()` | 미업로드 데이터 유무 확인 |
| `selectClassfyInfo(...)` | 분류 정보 조회 |

---

## 8. 하드웨어 통합

### 바코드 스캐너 (Windows 시리얼, V1.1)

`SerialPortService` — `flutter_libserialport` 또는 `serial_module_zin` (로컬 패키지) 기반.

```
연결 구성:
- 채널 1: serialPortService  (전역 싱글톤)
- 채널 2: serialPortService2 (전역 싱글톤)
- 데이터 구분자: ETX(0x03)
- 기본 설정: 9600 baud, 8N1
```

```dart
// CommonPortService 인터페이스
abstract class CommonPortService {
  Future<void> connect(String portName, {int baudRate});
  Future<void> disconnect();
  Stream<String> get scannedDataStream;
}
```

**스캐너 초기화 (View0001, View0002):**

```dart
// V1.1 — Android 분기 제거, 직접 할당
scannerPortService1 = serialPortService;
scannerPortService2 = serialPortService2;

if (useScanner) await scannerPortService1.connect(portName);
if (useScanner2) await scannerPortService2.connect(portName2);
```

### 피킹 인디케이터 초기화 (View0002)

```dart
// V1.1 — Android 분기 제거, Desktop만 사용
final transport = DesktopSerialTransport(indicatorPort);
globalPickingIndicatorService = PickingIndicatorService(transport);
await globalPickingIndicatorService!.initialize();
```

### BCU 초기화 (View0002)

```dart
// V1.1 — Android 분기 제거, Desktop만 사용
final transport = bcu_desktop.BcuDesktopSerialTransport(bcuPort);
globalBcuService = BcuService(transport);
await globalBcuService!.initialize();
```

---

## 9. API 통신

### 기본 설정

```dart
// 헤더
'Content-Type': 'application/x-www-form-urlencoded'
'AKey': '3D4Z21~42Y7240~mjoYu!s'

// 응답 형식
{
  "Code": "0",
  "Message": "Success",
  "dataList": [{ "KEY": [...] }]
}
```

- Base URL: 암호화된 Preferences에 저장 (`urlText`)
- HTTP 패키지: `http: ^1.3.0`

### API 엔드포인트

| 메서드 | 엔드포인트 | 설명 |
|--------|-----------|------|
| `checkLogin` | `POST /pry/dpc/login.do` | 로그인 |
| `selectPickInfo` | GET `/pry/dpc/dpc2101S_R_02.do` | 피킹 작업 목록 |
| `uploadPickInfo` | POST `/pry/dpc/dpc2101S_U_02.do` | 완료 피킹 업로드 |
| `selectCellMapping` | GET `/pry/dpc/dpc2101S_R_01.do` | 셀 매핑 조회 |
| `deleteCellMapping` | POST `/pry/dpc/dpc2101S_D_01.do` | 셀 매핑 삭제 |
| `updateCellMapping` | POST `/pry/dpc/dpc2101S_U_01.do` | 셀 매핑 저장 |
| `changeCellMapping` | POST `/pry/dpc/dpc2101S_UD_01.do` | 셀 매핑 변경 |
| `selectClassfyInfo` | GET `/SMCS/WrkInfo_R` | 분류 정보 |
| `checkUpdate` | GET | 앱 업데이트 확인 |

---

## 10. 로컬라이제이션

### 지원 언어

| 코드 | 언어 | 파일 |
|------|------|------|
| `KOR` | 한국어 (기본값) | `app_localizations_ko.dart` |
| `ENU` | English | `app_localizations_en.dart` |
| `CHN` | 中文 (简体) | `app_localizations_zh.dart` |
| `JPN` | 日本語 | `app_localizations_ja.dart` |

### 언어 변경

```dart
basicInfo.setLang('ENU');  // BasicInfo provider → UI 자동 리빌드
```

### 새 번역 추가

1. `app_localizations.dart`에 추상 getter 추가
2. 4개 언어 파일 모두에 구현 추가
3. 해당 ARB 파일에도 추가

---

## 11. 보안

### OS 보안 저장소 (flutter_secure_storage)

`EncryptedPreferences` 클래스는 `flutter_secure_storage`를 통해 Windows OS의 보안 저장소(DPAPI / Credential Manager)에 데이터를 저장합니다.

```dart
// encrypted_preferences.dart
class EncryptedPreferences {
  static const _storage = FlutterSecureStorage(
    wOptions: WindowsOptions(useBackwardCompatibility: false),
  );

  // String
  static Future<void> setEncryptedString(String key, String value) async {
    if (value.isEmpty) { await remove(key); return; }
    await _storage.write(key: key, value: value);
  }
  static Future<String?> getDecryptedString(String key) async =>
      await _storage.read(key: key);

  // Int
  static Future<void> setEncryptedInt(String key, int value) async =>
      await _storage.write(key: key, value: value.toString());
  static Future<int?> getDecryptedInt(String key) async {
    final value = await _storage.read(key: key);
    return value == null ? null : int.tryParse(value);
  }

  // Bool
  static Future<void> setEncryptedBool(String key, bool value) async =>
      await _storage.write(key: key, value: value.toString());
  static Future<bool?> getDecryptedBool(String key) async {
    final value = await _storage.read(key: key);
    return value == null ? null : value.toLowerCase() == 'true';
  }

  // Double
  static Future<void> setEncryptedDouble(String key, double value) async =>
      await _storage.write(key: key, value: value.toString());
  static Future<double?> getDecryptedDouble(String key) async {
    final value = await _storage.read(key: key);
    return value == null ? null : double.tryParse(value);
  }

  // List<String>
  static Future<void> setEncryptedStringList(String key, List<String> value) async =>
      await _storage.write(key: key, value: value.join(','));
  static Future<List<String>?> getDecryptedStringList(String key) async {
    final value = await _storage.read(key: key);
    return value == null ? null : value.split(',');
  }

  static Future<void> remove(String key) async =>
      await _storage.delete(key: key);
}
```

#### EncryptedPreferences 메서드 목록

| 메서드 | 타입 | 비고 |
|--------|------|------|
| `setEncryptedString` / `getDecryptedString` | `String` | 빈 값 전달 시 해당 키 자동 삭제 |
| `setEncryptedInt` / `getDecryptedInt` | `int` | 문자열로 직렬화 후 저장 |
| `setEncryptedBool` / `getDecryptedBool` | `bool` | `'true'` 문자열 비교 |
| `setEncryptedDouble` / `getDecryptedDouble` | `double` | 문자열로 직렬화 후 저장 |
| `setEncryptedStringList` / `getDecryptedStringList` | `List<String>` | `,` 구분자 join/split |
| `remove` | — | 키 삭제 |

#### Windows 옵션

`WindowsOptions(useBackwardCompatibility: false)` — 이전 버전(`shared_preferences` 기반) 데이터와의 하위 호환성을 비활성화. 마이그레이션 없이 이전 데이터는 읽히지 않음.

### API 키

`AKey: 3D4Z21~42Y7240~mjoYu!s` 가 소스에 하드코딩. 컴파일된 바이너리에서 추출 가능하므로 주의.

---

## 12. 의존성 (pubspec.yaml)

### V1.2 최종 의존성

```yaml
dependencies:
  flutter:
    sdk: flutter

  # 상태 관리 / 네트워크
  provider: ^6.1.2
  http: ^1.3.0

  # 데이터베이스 (Windows 전용)
  sqflite_common_ffi: ^2.3.5

  # 경로
  path: ^1.9.1
  path_provider: ^2.1.5

  # UI
  syncfusion_flutter_core: ^28.2.7
  syncfusion_flutter_datagrid: ^28.2.7
  flutter_expandable_fab: ^2.4.1
  file_picker: ^9.0.2
  webview_flutter: ^4.10.0

  # Windows 플랫폼
  window_manager: ^0.4.3
  device_info_plus: ^9.1.2

  # 보안 (OS 보안 저장소)
  flutter_secure_storage: ^9.2.4
  pointycastle: ^3.7.3

  # 로컬라이제이션 / 오디오
  intl: ^0.20.2
  audioplayers: ^6.5.0
  flutter_tts: ^4.2.5

  # 유틸리티
  logger: ^2.5.0
  package_info_plus: ^8.3.0
  url_launcher: ^6.3.1
  excel: ^4.0.6
  uuid: ^4.5.1
  json_serializable: ^6.9.4
  flutter_localization: ^0.3.2

  # 외부 로컬 패키지
  serial_module_zin:
    path: ../serial_module_zin
  ls_plc_cnet:
    path: ../ls_plc_cnet
```

### 변경된 패키지 (V1.2)

| 분류 | 패키지 | 내용 |
|------|--------|------|
| **추가** | `flutter_secure_storage: ^9.2.4` | OS 보안 저장소 연동 |
| **제거** | `encrypt: ^5.0.3` | 수동 AES-128 암호화 — `flutter_secure_storage`로 대체 |
| **제거** | `shared_preferences: ^2.2.2` | 평문 key-value 저장소 — `flutter_secure_storage`로 대체 |

---

## 13. Windows 플랫폼 구성

### 창 설정 (main.dart)

```dart
// 전체화면 + 타이틀바 숨김
await windowManager.ensureInitialized();
await windowManager.setSize(Size(1296, 839));  // 창틀 포함
await windowManager.setFullScreen(true);
await windowManager.setTitleBarStyle(TitleBarStyle.hidden, windowButtonVisibility: false);
await windowManager.show();
```

### 방향 고정

```dart
await SystemChrome.setPreferredOrientations([
  DeviceOrientation.landscapeLeft,
  DeviceOrientation.landscapeRight,
]);
```

### 백그라운드 동기화 (10초 타이머)

```dart
void _startWindowsTask() {
  Timer.periodic(const Duration(seconds: 10), windowsTask);
}

Future<void> windowsTask(Timer timer) async {
  await Biz().uploadPickInfo(langCd, cmpyId, fcltsId);
  await Biz().hasNotUploadedData();
}
```

### 로그 파일 위치

```
%USERPROFILE%\Documents\YYYYMMDD_HHMMSS_ms_app_logs.txt
```

---

## 14. 데이터 흐름

### 로그인 흐름

```
View0001 (UI)
  → 사용자 자격 증명 입력
  → Biz.checkLoginDpc(plantCd, id, sha512(pw), lang)
  → SearchResultControllerDpcM.checkLogin()
  → POST /pry/dpc/login.do
  → 성공 시 EncryptedPreferences에 plantCd, dpcName 저장
  → Navigator → View0002
```

### 피킹 다운로드 흐름

```
Biz.downloadPickInfo(lang, cmpy, fclts, user, oprn, wo)
  → API 서버에서 작업 목록 조회
  → DatabaseHelper.insertJobInfo() × N
  → JOB_INFO 상태 N (신규)
```

### 피킹 작업 흐름

```
1. 바코드 스캔
   → SerialPortService.scannedDataStream 스트림 수신

2. 제품 코드 추출

3. 로컬 DB 조회
   → DatabaseHelper.selectPickInfo()

4. PI 인디케이터 점등
   → IndicatorController.indicatorOn()     (PI 모듈)
   또는 BcuController.indicatorOn()        (BCU 모듈)

5. 사용자 수량 피킹

6. 확인 스캔

7. DB 업데이트
   → DatabaseHelper.updatePickInfo() → 상태 P (대기)

8. 백그라운드 동기화 (10초)
   → Biz.uploadPickInfo()
   → 성공 시 상태 Y (완료) → 삭제
```

### 백그라운드 동기화 흐름

```
[10초 Timer]
  → Biz.uploadPickInfo(lang, cmpy, fclts)
  → DatabaseHelper.selectUploadList()  (P 상태 조회)
  → SearchResultControllerDpcM.uploadPickInfo()  (서버 전송)
  → 성공: DatabaseHelper.changeStatusUploadList('P', 'Y')
  → 정리: 상태 Y 항목 삭제
```

---

## 15. 로깅

```dart
// 사용법
AppLogger.i('정보 메시지');
AppLogger.d('디버그 메시지');
AppLogger.w('경고 메시지');
AppLogger.e('에러 메시지');

// 현재 함수 이름 자동 포함
AppLogger.logCurrentFunction(data, "처리 완료");
```

- **파일 위치:** `%USERPROFILE%\Documents\YYYYMMDD_HHMMSS_ms_app_logs.txt`
- **인코딩:** UTF-8 with BOM
- **형식:** `[타임스탬프] [레벨] 메시지`

> **V1.1:** Android 권한 요청 코드 제거. Windows 경로만 사용.

---

## 16. 개발 워크플로

### 새 기능 추가 순서

1. `lib/models/`에 새 데이터 모델 생성 (필요 시)
2. `SearchResultControllerDpcM`에 API 메서드 추가
3. `Biz` 클래스에 비즈니스 로직 추가
4. 관련 Provider 업데이트 (필요 시)
5. `lib/views/`에 UI 생성/수정
6. 4개 언어 파일에 로컬라이제이션 문자열 추가
7. Windows에서 빌드 및 테스트

### 하드웨어 통합 수정

- **PI (권장):** `lib/pi/` 모듈
- **BCU:** `lib/bcu/` 모듈
- **스캐너:** `lib/util/service/serial_port_service.dart`
- `desktop_serial_transport.dart`만 수정 (android_usb_transport 없음)
- `StreamController<String>` 사용으로 데이터 이벤트 발행
- 실제 하드웨어로 테스트 필수

### 데이터베이스 변경

1. `DatabaseHelper.createTableJobInfo()`의 스키마 수정
2. `queries.dart`의 SQL 업데이트
3. 기존 사용자 마이그레이션 전략 수립 (`version` 파라미터 활용)

### 새 언어 추가

1. `app_localizations.dart`에 새 로케일 추가
2. `app_localizations_xx.dart` 파일 생성
3. ARB 파일 생성
4. `BasicInfo` provider의 언어 코드 목록 업데이트
5. `language_dialog.dart` UI 업데이트

---

## 17. 트러블슈팅

### 시리얼 포트 문제

```
증상: 포트 연결 실패
원인: 다른 앱이 포트 점유, 잘못된 포트 이름, 권한 부족
해결:
  1. 장치 관리자에서 포트 이름 확인 (예: "COM3")
  2. 다른 터미널 프로그램 종료
  3. 관리자 권한으로 앱 실행
  4. serial_module_zin 로컬 패키지 경로 확인
```

### PI/BCU 통신 실패

```
증상: PI 점등 불가, NAK 응답
해결:
  1. 포트 이름 및 baud rate 확인 (115200)
  2. 케이블/배선 점검
  3. PI ID 번호 확인 (1부터 시작)
  4. peripheral_device_analyze_dialog에서 진단 테스트 실행
```

### 빌드 실패

```bash
flutter clean
flutter pub get
# serial_module_zin, ls_plc_cnet 로컬 패키지가 ../serial_module_zin 경로에 있는지 확인
flutter build windows --release
```

### 데이터베이스 오류

```
증상: DB 초기화 실패, 쿼리 오류
해결:
  1. AppData/Roaming 폴더 권한 확인
  2. DB 파일 삭제 후 재시작
  3. Biz.closeDatabase() 호출 확인
```

### 로컬 패키지 의존성 오류

```
증상: serial_module_zin 또는 ls_plc_cnet 못 찾음
해결:
  1. 상위 디렉터리(../serial_module_zin, ../ls_plc_cnet) 존재 여부 확인
  2. 각 로컬 패키지에서 flutter pub get 실행
  3. pubspec.yaml path 경로 확인
```

### 보안 저장소 데이터 없음

```
증상: 앱 재설치 또는 useBackwardCompatibility 변경 후 저장된 값이 없음
원인: flutter_secure_storage의 WindowsOptions(useBackwardCompatibility: false) 설정으로
      이전 방식(shared_preferences 기반)의 데이터는 읽히지 않음
해결:
  1. 앱 설정 화면에서 값 재입력
  2. 기존 shared_preferences 데이터는 자동 마이그레이션되지 않음
```

---

### 여전히 존재하는 Android 빌드 인프라

`android/` 폴더와 관련 빌드 파일은 Flutter 프로젝트 구조상 존재하지만, **앱 코드 레벨에서는 완전히 분리**되었습니다. Windows 빌드에는 영향 없음.

---

## 관련 문서

| 문서 | 위치 | 내용 |
|------|------|------|
| PI 프로토콜 | `lib/pi/PI_PROTOCOL.md` | PI 이진 프로토콜 상세 |
| BCU 프로토콜 | `lib/bcu/BCU_PROTOCOL.md` | BCU 프로토콜 상세 |
| PI 모듈 가이드 | `lib/pi/pi_module_guide.md` | PI 모듈 통합 방법 |
| BCU 모듈 가이드 | `lib/bcu/bcu_module_guide.md` | BCU 모듈 통합 방법 |
| 버전 변경 이력 | `DOC/version_history.md` | 버전별 상세 변경 내역 |
| 이전 버전 문서 | `DOC/DPCW_V1.1.md` | V1.1 문서 |
| Claude 가이드 | `CLAUDE.md` | Claude Code 작업 가이드 |
