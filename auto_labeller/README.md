# 개발 메뉴얼

---

## 목차

1. [API 작성 요령]
2. [그리드 생성 방법]
3. [데이터 호출 방법]

---

## 1. API 작성 요령

### 구조

```
화면 (_searchXxx)
  └─ BizController.searchXxx()       ← 업무 로직 + 응답 가공
       └─ ApiController.postAsync()  ← 실제 HTTP 통신
```

### 1-1. BizController에 API 추가 (`lib/controllers/biz_controller.dart`)

```dart
// 조회 예시
Future<Map<String, dynamic>> searchXxx({
  required String mode,
  required String langCd,
}) async {
  final result = await _api.postAsync(
    url: '/pry/xxx/xxxAction.do',       // 서버 엔드포인트
    body: {
      'MODE': mode,
      'LANG_CD': langCd,
    },
  );

  if (result['Code'] != '0') return result; // 에러면 그대로 반환

  return {
    ...result,
    // dataListKey: 서버 응답의 최상위 키 (dataList, dataList1, dataList2 ...)
    // key: dataListKey 안에 있는 실제 데이터 키
    'dataList': _api.parseList(result: result, dataListKey: 'dataList', key: 'SERVER_KEY'),

    /** 테스트 API에서는 key가 존재하지만 실제 API에서는 존재하지 않을 예정 */
  };
}
```

**서버 응답 구조 예시:**

```json
/** 테스트 API에서는 SERVER_KEY라는 key가 존재하지만 실제 API에서는 존재하지 않을 예정 */

{
  "Code": "0",
  "Message": "OK",
  "dataList": [{ "SERVER_KEY": [{ "COL1": "값1", "COL2": "값2" }] }]
}
```

**dataList가 여러 개일 경우:**

```dart
    /** 테스트 API에서는 key가 존재하지만 실제 API에서는 존재하지 않을 예정 */
return {
  ...result,
  'dataList1': _api.parseList(result: result, dataListKey: 'dataList1', key: 'KEY1'),
  'dataList2': _api.parseList(result: result, dataListKey: 'dataList2', key: 'KEY2'),
};
```

---

### 1-2. 응답 구조 규칙


| 키          | 타입     | 설명                   |
| ---------- | ------ | -------------------- |
| `Code`     | String | `'0'` = 성공, 그 외 = 실패 |
| `Message`  | String | 성공/실패 메시지            |
| `dataList` | List   | 파싱된 데이터 목록           |


**에러 시 자동 반환 구조:**

```dart
// 네트워크 에러, 타임아웃
{'Code': '9999', 'Message': '서버에 연결할 수 없습니다.', 'dataList': []}

// HTTP 에러 (404, 500 등)
{'Code': '404', 'Message': 'Not Found', 'dataList': []}
```

---

### 1-3. 화면에서 실제 사용 예시

```dart
Future<void> _searchBoxInfo() async {
  final biz = ref.read(bizControllerProvider);
  final result = await biz.searchBoxInfo(boxNo: _boxNoCtrl.text, cmpyId: cmpyId);

  if (result['Code'] != '0') {
    // 에러 처리
    return;
  }

  final dataList = result['dataList'] as List<Map<String, dynamic>>;
  final box = dataList.first; // 첫 번째 행

  // 값 꺼내서 사용
  final boxNo  = box['BOX_NO']  as String;
  final itemNm = box['ITEM_NM'] as String;

  setState(() {
    _boxNoCtrl.text  = boxNo;
    _itemNmCtrl.text = itemNm;
  });
}
```

**모델로 받을 때:**

```dart
Future<void> _searchBoxInfo() async {
  final biz = ref.read(bizControllerProvider);
  final result = await biz.searchBoxInfo(boxNo: _boxNoCtrl.text, cmpyId: cmpyId);

  if (result['Code'] != '0') return;

  final dataList = result['dataList'] as List<Map<String, dynamic>>;
  final box = BoxModel.fromMap(dataList.first); // Map → 모델 변환

  // 모델 필드로 바로 접근
  setState(() {
    _boxNoCtrl.text  = box.boxNo;
    _itemNmCtrl.text = box.itemNm;
  });
}
```

---

## 2. 그리드 생성 방법

### 2-1 그리드 컨트롤러 선언

---

```dart
// idField: 행을 식별하는 고유 키 (선택 복원에 사용)
final _ctrl = ApGridController(idField: '고유키_필드명');
```

> `idField`는 그리드에서 선택한 행을 추적하는 용도입니다.
> 보통 PK 역할을 하는 필드명을 사용합니다.

---

### 2-2. 컬럼 정의

```dart
final _columns = [
  ApPlutoColumn(title: '표시명',   field: '서버키',  width: 200),
  ApPlutoColumn(title: '중앙정렬', field: '서버키2', width: 100, align: Alignment.center),
  ApPlutoColumn(title: '편집가능', field: '서버키3', width: 150, editable: true),
];
```


| 파라미터       | 필수  | 기본값          | 설명                       |
| ---------- | --- | ------------ | ------------------------ |
| `title`    | ✓   | -            | 헤더에 표시되는 텍스트             |
| `field`    | ✓   | -            | 데이터 Map의 키 이름 (서버 키와 일치) |
| `width`    | ✓   | -            | 컬럼 너비 (px)               |
| `align`    |     | `centerLeft` | 셀 텍스트 정렬                 |
| `editable` |     | `false`      | 셀 편집 가능 여부               |
| `sortable` |     | `true`       | 헤더 클릭 정렬 여부              |


### 2-3. 위젯 배치

```dart
ApPlutoGridWidget(
  columns: _columns,
  rows: [],                                    // 항상 빈 배열로 시작
  onLoaded: (e) => _ctrl.onLoaded(e.stateManager), // 반드시 연결
  onSorted: (e) => _ctrl.restoreSelection(),   // 정렬 후 선택 복원 (선택)
  onChanged: (e) => { /* 셀 편집 콜백 */ },   // editable 사용 시
),
```

---

### 2-4. dispose 처리

```dart
@override
void dispose() {
  _ctrl.dispose(); // 반드시 호출
  super.dispose();
}
```

---

### 2-5. 그리드 주요 메서드

```dart
// 데이터 주입  List<Map<String, dynamic>>  형태로만 넣어야 함
_ctrl.setGridData(dataList, _columns);

// 전체 초기화 (행 전체 삭제 + 선택 초기화)
_ctrl.clearGrid();

// 행 추가 (기본: 맨 뒤 삽입)
_ctrl.addRow({'COL1': 'NEW', 'COL2': ''}, _columns);
_ctrl.addRow({'COL1': 'NEW', 'COL2': ''}, _columns, prepend: true); // 맨 앞 삽입

// 행 삭제 (idField 기준)
_ctrl.deleteById('삭제할ID');

// 전체 행 가져오기 (Map)
final allRows = _ctrl.rows;

// 선택된 행 가져오기 (Map)
final selected = _ctrl.selectedRow;
if (selected != null) {
  final id = selected['COL1'];
}

// 전체 행 가져오기 (모델)
final models = _ctrl.modelRows(XxxModel.fromMap);

// 선택된 행 가져오기 (모델)
final model = _ctrl.selectedModel(XxxModel.fromMap);

// 셀 값 변경 — 선택된 행
_ctrl.updateSelectedCell('COL1', '새 값');
_ctrl.updateSelectedRow({'COL1': '새 값', 'COL2': 'Y'});

// 셀 값 변경 — idField로 행 지정
_ctrl.updateCellById('대상ID', 'COL1', '새 값');
_ctrl.updateRowById('대상ID', {'COL1': '새 값', 'COL2': 'Y'});
```

---

## 3. 데이터 호출 방법

### 3-1. 기본 조회 패턴

```dart
Future<void> _searchXxx() async {
  if (_isLoading) return; // 중복 요청 방지
  setState(() => _isLoading = true);

  final biz = ref.read(bizControllerProvider);
  final result = await biz.searchXxx(mode: 'R', langCd: 'KOR');

  if (result['Code'] == '0') {
    final dataList = result['dataList'] as List<Map<String, dynamic>>;
    _ctrl.setGridData(dataList, _columns);
  } else {
    // 에러 처리
  }

  if (mounted) setState(() => _isLoading = false);
}
```

---

### 3-2. 모델로 받고 싶을 때

```dart
// biz_controller에서 parseList 사용 (Map 반환)
'dataList': _api.parseList(result: result, dataListKey: 'dataList', key: 'KEY'),

// 화면에서 그리드에 주입 후 필요할 때 모델로 변환
_ctrl.setGridData(result['dataList'] as List<Map<String, dynamic>>, _columns);
final models = _ctrl.modelRows(XxxModel.fromMap); // 필요한 시점에 변환
```

---

### 3-3. 행 추가 / 삭제 패턴

```dart
// 행 추가
void _handleAdd() {
  _ctrl.addRow(
    {'COL1': '_new_${DateTime.now().millisecondsSinceEpoch}', 'COL2': ''},
    _columns,
  );
}

// 선택된 행 삭제
void _handleDelete() {
  final id = _ctrl.selectedId;
  if (id == null) return;
  _ctrl.deleteById(id);
}
```

---

### 3-4. 저장 패턴 (그리드 전체 데이터 전송)

```dart
Future<void> _handleSave() async {
  if (_isLoading) return;
  setState(() => _isLoading = true);

  final saveList = _ctrl.rows; // 그리드에서 현재 데이터 꺼냄

  final biz = ref.read(bizControllerProvider);
  final result = await biz.saveXxx(dataList: saveList);

  if (result['Code'] == '0') {
    await _searchXxx(); // 저장 후 재조회
  } else {
    // 에러 로직
  }

  if (mounted) setState(() => _isLoading = false);
}
```

---

### 3-5. 로딩 인디케이터 표시

```dart
// 버튼 비활성화
_toolBtn(
  label: '조회',
  onPressed: _isLoading ? null : _searchXxx, // null이면 회색 버튼
),

// 스피너 표시
if (_isLoading) ...[
  const SizedBox(width: 16),
  const SizedBox(
    width: 22,
    height: 22,
    child: CircularProgressIndicator(strokeWidth: 2.5),
  ),
],
```

---

## 4. 모델 작성 방법

### 4-1. 모델 파일 생성 (`lib/models/xxx_model.dart`)

```dart
class XxxModel {
  // 1. 생성자
  XxxModel({
    required this.rowSeq,
    required this.xxxId,
    required this.xxxNm,
    required this.useYn,
  });

  // 2. 필드 선언
  int rowSeq;       // int 타입
  String xxxId;     // String 타입
  String xxxNm;
  String useYn;

  // 3. fromMap - 서버 응답 Map → 모델 변환 (필수)
  factory XxxModel.fromMap(Map<String, dynamic> map) => XxxModel(
    // 서버가 String으로 내려올 때: "1" → 1
    rowSeq: int.tryParse(map['ROW_SEQ']?.toString() ?? '') ?? 0,
    // 서버가 int로 내려올 때: 1 → 1
    // rowSeq: (map['ROW_SEQ'] as int?) ?? 0,
    xxxId:  map['XXX_ID']?.toString() ?? '',
    xxxNm:  map['XXX_NM']?.toString() ?? '',
    useYn:  map['USE_YN']?.toString() ?? '',
  );
}
```

> `fromMap`은 `_ctrl.modelRows(XxxModel.fromMap)` 호출 시 내부에서 사용됩니다.
> 반드시 작성해야 합니다.

---

### 4-2. 타입별 변환 방법


| 서버 값 타입 | 변환 코드                                                  | 설명                                  |
| ------- | ------------------------------------------------------ | ----------------------------------- |
| String  | `map['KEY']?.toString() ?? ''`                         | null이면 빈 문자열                        |
| int     | `int.tryParse(map['KEY']?.toString() ?? '') ?? 0`      | 서버가 String으로 내려올 수 있으므로 반드시 이 방식 사용 |
| double  | `double.tryParse(map['KEY']?.toString() ?? '') ?? 0.0` | 동일 이유                               |
| bool    | `map['KEY'] == 'Y'`                                    | 'Y'/'N' 문자열을 bool로                  |


---

### 4-3. 모델 사용 예시

```dart
// 그리드 데이터 → 모델 리스트
final models = _ctrl.modelRows(XxxModel.fromMap);

// 선택된 행 → 모델
final model = _ctrl.selectedModel(XxxModel.fromMap);
if (model != null) {
  print(model.xxxNm);
}

// 모델 값 변경
models[0].xxxNm = '변경된 이름';

// biz 저장 시 모델 → Map 변환이 필요하면 그리드에서 rows로 꺼냄
final saveList = _ctrl.rows; // Map 리스트로 바로 전송
```

---

### 4-4. 실제 예시 (`lib/models/role_model.dart`)

```dart
class RoleModel {
  factory RoleModel.fromMap(Map<String, dynamic> map) => RoleModel(
    rowSeq:    int.tryParse(map['ROW_SEQ']?.toString() ?? '') ?? 0,
    roleId:    map['ROLE_ID']?.toString() ?? '',
    roleNm:    map['ROLE_NM']?.toString() ?? '',
    useYn:     map['USE_YN']?.toString() ?? '',
  );

  RoleModel({
    required this.rowSeq,
    required this.roleId,
    required this.roleNm,
    required this.useYn,
  });

  int rowSeq;
  String roleId;
  String roleNm;
  String useYn;
}
```

```dart
// 사용
final roles = _roleCtrl.modelRows(RoleModel.fromMap);
print(roles[0].roleNm);
```

---

## 5. 공통 위젯 사용법

> 전체 예시는 `lib/views/inner_views/screen_sample.dart` 참고
> import: `import '../widgets/ap_index.dart';`

---

### ApButton

```dart
ApButton(
  text: '저장',            // 버튼 텍스트
  onPressed: () {},        // 탭 콜백. null이면 자동 비활성화
  type: ApButtonType.primary, // primary(파랑) / secondary(회색) / danger(빨강) / success(초록)
  icon: Icons.save,        // 텍스트 앞 아이콘 (생략 가능)
  width: 120,              // 가로 크기. null이면 내용에 맞춤
  height: 40,              // 세로 크기 (기본 40)
  fontSize: 14,            // 텍스트 크기 (기본 14)
  isLoading: false,        // true면 스피너 표시 + 비활성화
  isFullWidth: false,      // true면 가로 꽉 채움
)
```

---

### ApTextField

```dart
ApTextField(
  label: '이름',           // 왼쪽 라벨 텍스트 (생략 가능)
  hint: '입력하세요',      // 입력 전 힌트 텍스트
  controller: _ctrl,       // 외부에서 값을 읽거나 쓸 때 사용
  type: ApTextFieldType.text, // text / number(숫자만) / password(마스킹)
  enabled: true,           // false면 회색 처리 + 입력 불가
  readOnly: false,         // true면 스타일 유지 + 입력만 불가 (표시 전용 권장)
  labelWidth: 80,          // 라벨 고정 너비. 여러 필드 정렬 시 사용
  width: 300,              // 위젯 전체 가로 크기
  onChanged: (v) {},       // 값이 바뀔 때마다 콜백
  onSubmitted: (v) {},     // 키보드 완료 버튼 눌렀을 때 콜백
  errorText: '필수 입력',  // 필드 아래 빨간 에러 문구
)
// 결과 표시용은 enabled: false 대신 readOnly: true 권장 (스타일 유지됨)
```

---

### ApTextArea

```dart
ApTextArea(
  label: '비고',           // 왼쪽 라벨 텍스트 (생략 가능)
  hint: '내용을 입력하세요',
  controller: _ctrl,
  height: 120,             // 위젯 전체 높이 고정
  minLines: 3,             // 최소 줄 수 (기본 3)
  maxLines: 6,             // 최대 줄 수 (기본 6)
  maxLength: 200,          // 최대 글자 수. 설정 시 카운터 표시
  enabled: true,
  readOnly: false,
  labelWidth: 80,
)
```

---

### ApComboBox

```dart
ApComboBox<String>(
  items: const [                         // 드롭다운 목록 (필수)
    ApComboItem(value: 'A', label: '항목A'),
    ApComboItem(value: 'B', label: '항목B'),
  ],
  value: _selected,                      // 현재 선택된 값
  onChanged: (v) => setState(() => _selected = v), // 선택 변경 콜백
  label: '구분',                         // 왼쪽 라벨 텍스트 (생략 가능)
  hint: '선택하세요',                    // 미선택 시 힌트
  enabled: true,
  width: 300,                            // 위젯 전체 가로 크기
  labelWidth: 80,
  dropdownMaxHeight: 300,                // 드롭다운 메뉴 최대 높이 (기본 300)
)
```

---

### ApRadioGroup

```dart
ApRadioGroup<String>(
  items: const [                         // 라디오 항목 (필수)
    ApRadioItem(value: 'M', label: '남'),
    ApRadioItem(value: 'F', label: '여'),
  ],
  value: _gender,                        // 현재 선택된 값 (필수)
  onChanged: (v) => setState(() => _gender = v), // 선택 변경 콜백 (필수)
  label: '성별',                         // 그룹 왼쪽 라벨 (생략 가능)
  direction: Axis.horizontal,            // 항목 배치 방향 (horizontal / vertical)
  enabled: true,
  labelWidth: 60,
)
```

---

### ApCheckbox

```dart
ApCheckbox(
  value: _checked,                       // 현재 체크 상태 (필수)
  onChanged: (v) => setState(() => _checked = v), // 변경 콜백 (필수)
  label: '동의',                         // 오른쪽 텍스트. null이면 체크박스만 표시
  enabled: true,
  labelWidth: 80,                        // 라벨 고정 너비
)
```

---

### ApDatePicker

```dart
ApDatePicker(
  value: _date,                          // 현재 선택된 날짜
  onChanged: (v) => setState(() => _date = v), // 날짜 선택 콜백
  label: '날짜',                         // 왼쪽 라벨 (생략 가능)
  hint: '날짜를 선택하세요',             // 미선택 시 힌트 (기본값 동일)
  format: 'yyyy-MM-dd',                  // 날짜 표시 포맷 (기본 yyyy-MM-dd)
  enabled: true,                         // false면 달력 팝업 안 열림
  width: 300,
  labelWidth: 80,
  firstDate: DateTime(2000),             // 선택 가능한 최소 날짜 (기본 2000-01-01)
  lastDate: DateTime(2100),              // 선택 가능한 최대 날짜 (기본 2100-12-31)
)
```

---

### ApCard

```dart
ApCard(
  child: Text('내용'),    // 카드 안 위젯 (필수)
  backgroundColor: AppTheme.grey50, // 배경색 (기본 white)
  borderColor: AppTheme.primaryColor, // 테두리 색. null이면 테두리 없음
  borderWidth: 1,         // 테두리 두께 (기본 1)
  hasShadow: true,        // false면 그림자 제거
  borderRadius: 12,       // 모서리 둥글기 (기본 12)
  padding: EdgeInsets.all(16), // 카드 내부 여백 (기본 16)
  margin: EdgeInsets.all(8),   // 카드 외부 여백 (기본 8)
  width: 300,
  height: 200,
)
```

---

### ApAlertDialog

```dart
// 확인 전용
await ApAlertDialog.show(
  context: context,
  title: '알림',           // 다이얼로그 제목
  message: '처리되었습니다.', // 본문 내용
  confirmText: '확인',     // 확인 버튼 텍스트 (기본 '확인')
  showCancelButton: false, // false면 확인 버튼만 표시
);

// 확인/취소 — 확인: true, 취소/바깥클릭: false/null 반환
final result = await ApAlertDialog.show(
  context: context,
  title: '확인',
  message: '삭제하시겠습니까?',
  confirmText: '삭제',
  cancelText: '취소',      // 취소 버튼 텍스트 (기본 '취소')
);
if (result == true) { /* 확인 눌렀을 때 */ }
```

---

