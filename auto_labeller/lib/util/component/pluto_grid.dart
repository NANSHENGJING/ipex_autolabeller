import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';

import '../../theme/app_theme.dart';

/// 컬럼 헬퍼 커스텀
// ignore: non_constant_identifier_names
PlutoColumn ApPlutoColumn({
  /// 헤더에 표시되는 텍스트
  required String title,

  /// PlutoRow.cells 맵의 키 — 데이터 바인딩에 사용
  required String field,

  /// 컬럼 초기 너비 (px)
  double width = 40,

  /// true 이면 더블클릭으로 셀 편집 가능 (기본 false)
  bool editable = false,

  /// true 이면 헤더 클릭으로 오름차순/내림차순 정렬 가능 (기본 true)
  bool sortable = true,

  /// 헤더 배경색 (기본 진남색 #001C58)
  Color headerColor = const Color(0xff001C58),

  /// 셀 텍스트 정렬 (기본 좌측)
  Alignment align = Alignment.center,

  /// 셀 렌더러 커스텀. null 이면 기본 렌더러 사용
  PlutoColumnRenderer? renderer,

  /// 셀 텍스트 크기 (기본 12)
  double fontSize = 12,
}) {
  return PlutoColumn(
    title: title,
    field: field,
    type: PlutoColumnType.text(),
    width: width,
    minWidth: 20,
    enableEditingMode: editable,
    enableSorting: sortable,
    titleTextAlign: PlutoColumnTextAlign.center,
    backgroundColor: headerColor,
    cellPadding: EdgeInsets.zero,
    renderer:
        renderer ??
        (ctx) => ApCellText(
          stateManager: ctx.stateManager,
          row: ctx.row,
          value: ctx.cell.value.toString(),
          align: align,
          fontSize: fontSize,
        ),
  );
}

///
class ApPlutoGridWidget extends StatelessWidget {
  const ApPlutoGridWidget({
    super.key,
    required this.columns,
    required this.rows,
    required this.onLoaded,
    this.onSorted,
    this.onChanged,
    this.autoFill = true,
    this.headerFontSize = 15,
  });

  /// 컬럼 목록
  final List<PlutoColumn> columns;

  /// 초기 행 목록. 보통 [] 로 시작하고 onLoaded 에서 받은 stateManager 로 주입
  final List<PlutoRow> rows;

  /// 그리드 초기화 완료 콜백 — stateManager 를 꺼내 저장하는 용도로 사용
  final void Function(PlutoGridOnLoadedEvent) onLoaded;

  /// 헤더 클릭 정렬 후 콜백 (optional) — 정렬 후 선택 행 복원 등에 활용
  final void Function(PlutoGridOnSortedEvent)? onSorted;

  /// 셀 값 변경 후 콜백 (optional) — 인라인 편집 결과 처리에 활용
  final void Function(PlutoGridOnChangedEvent)? onChanged;

  /// header font size
  final double headerFontSize;

  /// true 이면 컬럼 너비를 비율 유지하며 그리드 너비에 꽉 맞춤 (기본 true)
  final bool autoFill;

  static Color _defaultRowColor(PlutoRowColorContext ctx) =>
      ctx.rowIdx.isEven ? Colors.white : const Color(0xfff5f5f5);

  final _localeText = const PlutoGridLocaleText.korean();

  @override
  Widget build(BuildContext context) {
    return PlutoGrid(
      columns: columns,
      rows: rows,
      onLoaded: onLoaded,
      onSorted: onSorted,
      onChanged: onChanged,
      rowColorCallback: _defaultRowColor,
      configuration: PlutoGridConfiguration(
        localeText: _localeText,
        style: PlutoGridStyleConfig(
          columnHeight: 40,
          rowHeight: 50,
          enableGridBorderShadow: false,
          gridBorderColor: Colors.transparent,
          gridBackgroundColor: Colors.transparent,
          rowColor: Colors.white,
          oddRowColor: const Color(0xfff5f5f5),
          activatedColor: AppTheme.primaryColor,
          activatedBorderColor: Colors.transparent,
          inactivatedBorderColor: Colors.transparent, // 비활성화 시 테두리 색상
          enableColumnBorderVertical: false,
          enableCellBorderVertical: false, // 셀 테두리 색상
          enableCellBorderHorizontal: false, // 셀 테두리 색상
          columnTextStyle: TextStyle(
            fontFamily: AppTheme.font,
            color: Colors.white,
            fontSize: headerFontSize,
            fontWeight: FontWeight.w500,
          ),
        ),
        columnSize: PlutoGridColumnSizeConfig(
          autoSizeMode: autoFill ? PlutoAutoSizeMode.scale : PlutoAutoSizeMode.none,
        ),
        scrollbar: const PlutoGridScrollbarConfig(
          isAlwaysShown: true,
          onlyDraggingThumb: false,
        ),
      ),
    );
  }
}

// 그리드 컨트롤러
class ApGridController {
  ApGridController({required this.idField});

  /// 선택 행을 식별할 컬럼 field 명
  final String idField;

  PlutoGridStateManager? _sm;
  String? _selectedId;
  PlutoRow? _lastRow;
  bool _disposed = false;

  /// stateManager 등록
  void onLoaded(PlutoGridStateManager sm) {
    _sm = sm;
    sm.addListener(_onChanged);
  }

  /// 현재 선택된 행의 ID. 선택 없으면 null.
  String? get selectedId => _selectedId;

  /// 전체 행 데이터를 Map 리스트로 반환
  List<Map<String, dynamic>> get rows {
    if (_sm == null || _disposed) return [];
    return _sm!.refRows
        .map((row) => {for (final e in row.cells.entries) e.key: e.value.value})
        .toList();
  }

  /// 현재 선택된 행 데이터를 Map으로 반환. 선택 없으면 null.
  Map<String, dynamic>? get selectedRow {
    if (_sm == null || _disposed) return null;
    final cur = _sm?.currentRow;
    if (cur == null) return null;
    return {for (final e in cur.cells.entries) e.key: e.value.value};
  }

  /// 전체 행을 모델 리스트로 반환
  List<T> modelRows<T>(T Function(Map<String, dynamic>) fromMap) {
    return rows.map(fromMap).toList();
  }

  /// 선택된 행을 모델로 반환. 선택 없으면 null.
  T? selectedModel<T>(T Function(Map<String, dynamic>) fromMap) {
    final row = selectedRow;
    if (row == null) return null;
    return fromMap(row);
  }

  /// 현재 선택된 행의 단일 셀 값 변경
  void updateSelectedCell(String field, dynamic value) {
    if (_sm == null || _disposed) return;
    final cell = _sm?.currentRow?.cells[field];
    if (cell == null) return;
    _sm!.changeCellValue(cell, value, force: true);
  }

  /// 현재 선택된 행의 여러 셀 값 변경
  void updateSelectedRow(Map<String, dynamic> values) {
    if (_sm == null || _disposed) return;
    final row = _sm?.currentRow;
    if (row == null) return;
    for (final entry in values.entries) {
      final cell = row.cells[entry.key];
      if (cell != null) _sm!.changeCellValue(cell, entry.value, force: true);
    }
  }

  /// idField 값으로 행을 찾아 단일 셀 값 변경
  void updateCellById(String id, String field, dynamic value) {
    if (_sm == null || _disposed) return;
    for (final row in _sm!.refRows) {
      if (row.cells[idField]?.value.toString() == id) {
        final cell = row.cells[field];
        if (cell != null) _sm!.changeCellValue(cell, value, force: true);
        return;
      }
    }
  }

  /// idField 값으로 행을 찾아 여러 셀 값 변경
  void updateRowById(String id, Map<String, dynamic> values) {
    if (_sm == null || _disposed) return;
    for (final row in _sm!.refRows) {
      if (row.cells[idField]?.value.toString() == id) {
        for (final entry in values.entries) {
          final cell = row.cells[entry.key];
          if (cell != null) _sm!.changeCellValue(cell, entry.value, force: true);
        }
        return;
      }
    }
  }

  /// 행 추가. prepend: true → 맨 앞, false → 맨 뒤
  void addRow(
    Map<String, dynamic> data,
    List<PlutoColumn> columns, {
    bool prepend = false,
  }) {
    if (_sm == null || _disposed) return;
    final row = PlutoRow(
      cells: {
        for (final col in columns)
          col.field: PlutoCell(value: data[col.field]?.toString() ?? ''),
      },
    );
    final index = prepend ? 0 : _sm!.refRows.length;
    _sm!.insertRows(index, [row]);
  }

  /// idField 값으로 행 삭제
  void deleteById(String id) {
    if (_sm == null || _disposed) return;
    final target = _sm!.refRows.firstWhere(
      (row) => row.cells[idField]?.value.toString() == id,
      orElse: () => PlutoRow(cells: {}),
    );
    if (target.cells.isEmpty) return;
    _sm!.removeRows([target]);
    if (_selectedId == id) {
      _selectedId = null;
      _lastRow = null;
    }
  }

  /// 그리드 전체 초기화 (전체 행 삭제 + 선택 초기화)
  void clearGrid() {
    if (_sm == null || _disposed) return;
    _sm!.removeAllRows();
    _selectedId = null;
    _lastRow = null;
  }

  /// 선택 초기화
  void clearSelection() => _selectedId = null;

  /// 선택 행 복원 + 스크롤
  void restoreSelection() => _restoreSelection();

  /// 리스너 해제
  void dispose() {
    _disposed = true;
    _sm?.removeListener(_onChanged);
    _sm = null;
  }

  /// PlutoRow 변환 후 그리드에 주입 + 이전 선택 행 복원
  void setGridData(List<Map<String, dynamic>> data, List<PlutoColumn> columns) {
    if (_sm == null || _disposed) return;

    // final rows = dataList.map((item) => PlutoRow(
    //       cells: {
    //         'ROLE_ID': PlutoCell(value: item['ROLE_ID'] ?? ''),
    //         'ROLE_NM': PlutoCell(value: item['ROLE_NM'] ?? ''),
    //       },
    //     )).toList();

    //     ---
    //   stateManager.removeAllRows();
    //   stateManager.appendRows(rows);

    final rows =
        data
            .map(
              //data 하나씩 처리
              (item) => PlutoRow(
                cells: {
                  for (final col in columns)
                    col.field: PlutoCell(value: item[col.field]?.toString() ?? ''),
                },
              ),
            )
            .toList();

    _sm!.removeAllRows();
    _sm!.appendRows(rows);

    // 다음 프레임에 선택 복원 + 스크롤바 초기 표시
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed) return;
      _restoreSelection();
      // 미세하게 스크롤해서 스크롤바 보이도록
      final ctrl = _sm?.scroll.vertical;
      if (ctrl != null) {
        ctrl.jumpTo(0.1);
        ctrl.jumpTo(0.0);
      }
    });
  }

  // 선택 행 복원 + 스크롤
  void _restoreSelection() {
    if (_sm == null || _sm!.refRows.isEmpty) return;
    if (_selectedId == null) return;

    int idx = 0;
    for (int i = 0; i < _sm!.refRows.length; i++) {
      if (_sm!.refRows[i].cells[idField]?.value.toString() == _selectedId) {
        idx = i;
        break;
      }
    }

    _sm!.setCurrentCell(_sm!.refRows[idx].cells.values.first, idx);
    _sm!.moveScrollByRow(PlutoMoveDirection.up, idx + 1);
  }

  // 선택 행 변경 감지
  void _onChanged() {
    if (_disposed) return;
    final cur = _sm?.currentRow;
    if (cur == null || identical(cur, _lastRow)) return;
    _lastRow = cur;
    _selectedId = cur.cells[idField]?.value.toString(); // 선택 행 ID 저장
  }
}

// 커스텀 셀 텍스트 렌더러
class ApCellText extends StatefulWidget {
  const ApCellText({
    super.key,
    required this.stateManager,
    required this.row,
    required this.value,
    this.align = Alignment.centerLeft,
    this.fontSize = 18,
  });

  final PlutoGridStateManager stateManager;
  final PlutoRow row;
  final String value;
  final Alignment align;
  final double fontSize;

  @override
  State<ApCellText> createState() => ApCellTextState();
}

class ApCellTextState extends State<ApCellText> {
  /// 초기화
  @override
  void initState() {
    super.initState();
    widget.stateManager.addListener(_rebuild); // 그리드 선택 변경 감지
  }

  @override
  void didUpdateWidget(ApCellText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stateManager != widget.stateManager) {
      oldWidget.stateManager.removeListener(_rebuild);
      widget.stateManager.addListener(_rebuild); // 그리드 선택 변경 감지
    }
  }

  @override
  void dispose() {
    widget.stateManager.removeListener(_rebuild); // 그리드 선택 변경 감지 해제
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isSelected =
        widget.stateManager.hasFocus &&
        widget.stateManager.currentRow?.key == widget.row.key;
    return Container(
      alignment: widget.align,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        widget.value,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: AppTheme.font,
          fontSize: widget.fontSize,
          fontWeight: FontWeight.w500,
          color: isSelected ? Colors.white : null,
        ),
      ),
    );
  }
}
