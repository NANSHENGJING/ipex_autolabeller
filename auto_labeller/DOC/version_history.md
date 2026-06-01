# DPCW 버전 변경 이력

---

## V1.2 (2026-03-27)

### 변경 파일
- `lib/util/encrypted_preferences.dart` — 암호화 저장소 구현 교체
- `pubspec.yaml` — 의존성 변경

### 보안 모듈 전면 교체: encrypt → flutter_secure_storage

#### 제거
| 항목 | 내용 |
|------|------|
| 패키지 | `encrypt: ^5.0.3` — 수동 AES-128 암호화 라이브러리 |
| 패키지 | `shared_preferences: ^2.2.2` — 평문 key-value 저장소 |
| 패턴 | `crypt_util.dart` 의존 (AES key/IV 하드코딩 방식) |

#### 추가
| 항목 | 내용 |
|------|------|
| 패키지 | `flutter_secure_storage: ^9.2.4` — OS 보안 저장소 연동 |
| 옵션 | `WindowsOptions(useBackwardCompatibility: false)` |

#### EncryptedPreferences 메서드 변경

| 변경 분류 | 메서드 | 내용 |
|-----------|--------|------|
| **변경** | `setEncryptedString` | 빈 값(`value.isEmpty`) 전달 시 해당 키 자동 삭제(`remove`) 후 반환 추가 |
| **추가** | `setEncryptedInt` / `getDecryptedInt` | int 타입 암호화 저장/조회 |
| **추가** | `setEncryptedBool` / `getDecryptedBool` | bool 타입 암호화 저장/조회 (`'true'` 문자열 비교) |
| **추가** | `setEncryptedDouble` / `getDecryptedDouble` | double 타입 암호화 저장/조회 |
| **추가** | `setEncryptedStringList` / `getDecryptedStringList` | `List<String>` 타입 저장/조회 (`,` 구분자 join/split) |

#### 보안 방식 변경 전/후 비교

| 항목 | V1.1 (이전) | V1.2 (현재) |
|------|------------|------------|
| 저장소 | `shared_preferences` (평문 저장 후 앱 레벨 암호화) | `flutter_secure_storage` (OS 보안 저장소) |
| 암호화 방식 | AES-128 (키/IV 소스코드 하드코딩) | Windows DPAPI / Credential Manager (OS 관리) |
| 키 관리 | 소스코드 내 32바이트 문자열 리터럴 | OS가 자동 관리 |
| 보안 위험 | 컴파일된 바이너리에서 키 추출 가능 | OS 계정 보호 수준 |

---

## V1.1 (2026-03-27)

### 변경 요약: Android/iOS 관련 코드 전체 제거, Windows 전용 빌드로 전환

#### 제거된 패키지
| 패키지 | 이유 |
|--------|------|
| `usb_serial: ^0.5.2` | Android USB |
| `flutter_background_service: ^5.1.0` | Android 백그라운드 서비스 |
| `sqflite: ^2.4.2` | Android/iOS SQLite |
| `sqflite_common_ffi_web: ^1.0.0` | 웹 SQLite |
| `permission_handler: ^11.4.0` | Android 권한 처리 |

#### 제거된 파일
| 파일 경로 | 이유 |
|-----------|------|
| `lib/util/service/usb_port_service.dart` | Android USB 서비스 |
| `lib/util/service/usb_serial_port.dart` | Android USB 시리얼 포트 |
| `lib/pi/services/.../android_usb_transport.dart` | PI Android USB 전송 |
| `lib/bcu/services/.../android_usb_transport.dart` | BCU Android USB 전송 |
| `lib/views/dialogs/peripheral_dialog copy.dart` | 중복 파일, Android 코드 포함 |

#### 단순화된 파일
| 파일 | 변경 내용 |
|------|-----------|
| `main.dart` | UsbPortService Provider 제거 |
| `logger.dart` | Windows 경로만 사용, permission_handler 제거 |
| `database_helper.dart` | Windows FFI만 사용 (모바일/웹 분기 제거) |
| 모든 뷰 | `Platform.isAndroid` 분기 제거 |

---

## V1.0 (2026-03-27)

초기 문서 작성 (멀티플랫폼 — Android, iOS, Windows 지원)
