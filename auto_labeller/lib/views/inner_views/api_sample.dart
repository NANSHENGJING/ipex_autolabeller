import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyraon_dpc_m/models/role_model.dart';

import '../../controllers/biz_controller.dart';
import '../../theme/app_theme.dart';
import '../../util/component/pluto_grid.dart';
import '../widgets/ap_index.dart';

class ApiSample extends ConsumerStatefulWidget {
  const ApiSample({super.key});

  @override
  ConsumerState<ApiSample> createState() => _ApiSampleState();
}

class _ApiSampleState extends ConsumerState<ApiSample> {
  // 그리드 컨트롤러 — 선택, 데이터 주입을 담당
  final _ctrl = ApGridController(idField: 'KWRD_ID');
  final _roleCtrl = ApGridController(idField: 'ROLE_ID');

  // 텍스트 필드 컨트롤러
  final TextEditingController _roleNmController = TextEditingController();

  // 로딩 상태 - 상태로 빼기로
  bool _isLoading = false;

  // 그리드 컬럼
  final _columns = [
    ApPlutoColumn(title: 'KWRD_ID', field: 'KWRD_ID', width: 180),
    ApPlutoColumn(title: 'KWRD_NM', field: 'KWRD_NM', width: 400),
  ];

  // 역할 그리드 컬럼
  final _roleColumns = [
    ApPlutoColumn(title: '역할ID', field: 'ROLE_ID', width: 100),
    ApPlutoColumn(title: '역할명', field: 'ROLE_NM', width: 160),
    ApPlutoColumn(title: '사용', field: 'USE_YN', width: 60, align: Alignment.center),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _roleCtrl.dispose();
    _roleNmController.dispose();
    super.dispose();
  }

  // 조회
  Future<void> _searchKwrd() async {
    if (_isLoading) return; // 이미 로딩 중이면 중복 요청 방지

    setState(() => _isLoading = true); // 로딩 상태 설정
    // 비지니스 로직 인스턴스 가져오기
    final biz = ref.read(bizControllerProvider);
    // API 요청 실행
    final result = await biz.searchKwrd(mode: 'R', langCd: 'KOR', loginBfDataYn: 'Y');

    // 응답 파싱 Code 가 0 이면 성공, 아니면 실패
    if (result['Code'] == '0') {
      // 응답 파싱 dataList 셋
      // as 넣어주는 이유 타입 에러 방지  만약 틀리면 앱자체가 먹통이 되버림
      final kwrdDataList = result['dataList'] as List<Map<String, dynamic>>;

      // 그리드 데이터 주입
      _ctrl.setGridData(kwrdDataList, _columns);
    } else {
      // 에러 메시지 로직
      if (mounted) {
        await ApAlertDialog.show(
          context: context,
          title: '오류',
          message: result['Message'] ?? '오류가 발생했습니다.',
          confirmText: '확인',
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  // 행 추가 — addRow 예시
  void _handleAdd() {
    _ctrl.addRow(
      {'KWRD_ID': '_new_${DateTime.now().millisecondsSinceEpoch}', 'KWRD_NM': '추가된 데이터'},
      _columns,
      prepend: true, // prepend: true → 맨 앞, false → 맨 뒤 [기본값 false이므로 생략 가능]
    );
  }

  // 선택 행 삭제 — deleteById 예시
  void _handleDelete() {
    // 선택된 행의 ID 가져오기
    final id = _ctrl.selectedId;

    if (id == null) return;

    // 특정 ID로 행 삭제
    _ctrl.deleteById(id);
  }

  // 초기화
  void _handleClear() {
    _ctrl.clearGrid();
  }

  // 역할 조회
  Future<void> _handleRoleModelSearch() async {
    if (_isLoading) return; // 이미 로딩 중이면 중복 요청 방지

    setState(() {
      _isLoading = true; // 로딩 상태 설정
      _roleNmController.text = ''; // 텍스트 필드 초기화
    });
    // 비지니스 로직 인스턴스 가져오기
    final biz = ref.read(bizControllerProvider);

    // API 요청 실행
    final result = await biz.searchRole(
      mode: 'R',
      langCd: 'KOR',
      userId: 'admin',
      useYn: 'Y',
      cmpyId: '1',
    );

    // 응답 파싱 Code 가 0 이면 성공, 아니면 실패
    if (result['Code'] == '0') {
      // 응답 파싱 dataList 셋
      final roleModelList = result['dataList'] as List<Map<String, dynamic>>;

      // 그리드 데이터 주입
      _roleCtrl.setGridData(roleModelList, _roleColumns);

      // 만약 모델이 필요하다 한다면 그리드에서 모델 리스트를 가져오기
      final roleModelList2 = _roleCtrl.modelRows(RoleModel.fromMap);
      log(roleModelList2[0].roleId.toString());
    } else {
      // 에러 메시지 출력
      if (mounted) {
        await ApAlertDialog.show(
          context: context,
          title: '오류',
          message: result['Message'] ?? '오류가 발생했습니다.',
          confirmText: '확인',
        );
      }
    }

    // 로딩 상태 해제 및 화면 갱신
    if (mounted) setState(() => _isLoading = false);
  }

  // 값 변경
  void _handleRoleModelValueChange() {
    // 선택된 행의 모델을 가져오기 (없으면 종료)
    final selected = _roleCtrl.selectedModel(RoleModel.fromMap);

    // 3번째 행의 역할ID 가져오기
    final roleId = _roleCtrl.modelRows(RoleModel.fromMap)[3].roleId;

    if (selected == null) return;

    final newNm = '${selected.roleNm} 123';

    // 특정 Cell 이나 행을 변경할 때 사용하는 메서드 예시

    // 예시 1: 선택된 행의 단일 셀 변경
    // _roleCtrl.updateSelectedCell('ROLE_NM', newNm);

    // 예시 2: 선택된 행의 여러 셀 동시 변경
    // _roleCtrl.updateSelectedRow({'ROLE_NM': newNm, 'USE_YN': 'N'});

    // 예시 3: ROLE_ID 로 행을 찾아 단일 셀 변경
    // _roleCtrl.updateCellById(roleId, 'ROLE_NM', newNm);

    // 예시 4: ROLE_ID 로 행을 찾아 여러 셀 동시 변경
    _roleCtrl.updateRowById(roleId, {'ROLE_NM': newNm, 'USE_YN': 'N'});

    _roleNmController.text = newNm;
    setState(() {});
  }

  // 초기화
  void _handleRoleModelClear() {
    _roleCtrl.clearGrid();
  }

  // 토큰 조회 확인
  void _handleTokenCheck() async {
    final biz = ref.read(bizControllerProvider);
    final result = await biz.checkToken();

    if (result['code'] == '0') {
      final dataList1 = result['dataList1'] as List<Map<String, dynamic>>;
      log('dataList1: $dataList1');
    } else {
      if (mounted) {
        await ApAlertDialog.show(
          context: context,
          title: '오류',
          message: result['Message'] ?? '오류가 발생했습니다.',
          confirmText: '확인',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppTheme.baseWidth,
      height: AppTheme.baseHeight - 130,
      color: AppTheme.bgLight,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            SizedBox(
              height: 40,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Text('API 샘플 ', style: AppTheme.textLarge),
                  const SizedBox(width: 8),
                  const SizedBox(width: 8),
                  ApButton(
                    text: '토큰 조회 확인',
                    onPressed: _handleTokenCheck,
                    height: 40,
                    width: 150,
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // 좌우 분할
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 왼쪽: PlutoGrid 영역
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ApButton(
                                text: '조회',
                                onPressed: _isLoading ? null : _searchKwrd,
                                width: 110,
                              ),
                              const SizedBox(width: 8),
                              ApButton(text: '추가', onPressed: _handleAdd, width: 110),
                              const SizedBox(width: 8),
                              ApButton(
                                text: '삭제',
                                type: ApButtonType.danger,
                                onPressed: _handleDelete,
                                width: 110,
                              ),
                              const SizedBox(width: 8),
                              ApButton(
                                text: '초기화',
                                type: ApButtonType.danger,
                                onPressed: _handleClear,
                                width: 110,
                              ),
                              if (_isLoading) ...[
                                const SizedBox(width: 16),
                                const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: ApPlutoGridWidget(
                            columns: _columns,
                            rows: [],
                            onLoaded: (e) => _ctrl.onLoaded(e.stateManager),
                            onSorted: (e) => _ctrl.restoreSelection(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 구분선
                  const VerticalDivider(width: 1, thickness: 1),
                  SizedBox(
                    width: 350,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ApButton(
                                    text: '조회(모델)',
                                    onPressed: _isLoading ? null : _handleRoleModelSearch,
                                    width: 110,
                                    fontSize: 13,
                                  ),
                                  const SizedBox(width: 8),
                                  ApButton(
                                    text: '그리드 값 변경',
                                    onPressed: _handleRoleModelValueChange,
                                    width: 110,
                                    fontSize: 10,
                                  ),
                                  const SizedBox(width: 8),
                                  ApButton(
                                    text: '초기화',
                                    type: ApButtonType.danger,
                                    onPressed: _handleRoleModelClear,
                                    width: 110,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              if (_roleCtrl.modelRows(RoleModel.fromMap).isNotEmpty)
                                Text(
                                  ' ${_roleCtrl.modelRows(RoleModel.fromMap)[0].roleNm}',
                                ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _roleNmController,
                                decoration: const InputDecoration(labelText: ''),
                              ),
                              const SizedBox(height: 10),
                              // 역할 그리드
                              Expanded(
                                child: ApPlutoGridWidget(
                                  columns: _roleColumns,
                                  rows: [],
                                  onLoaded: (e) => _roleCtrl.onLoaded(e.stateManager),
                                  onSorted: (e) => _roleCtrl.restoreSelection(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
