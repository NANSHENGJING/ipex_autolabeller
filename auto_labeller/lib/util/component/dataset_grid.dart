import 'package:flutter/material.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';
// ignore: depend_on_referenced_packages
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

// ignore: must_be_immutable
class DatasetGrid extends StatefulWidget {
  //<key, size>

  DatasetGrid({
    super.key,
    required this.columnList,
    required this.dataList,
    required this.onCellPressed,
    required this.onRowPressed,
    this.sizedColumnList = const [],
    this.selectedRowIndex = -1,
  });
  late List<Map<String, dynamic>> columnList; //columnList의 key에 Btn이 포함되어 있으면 Button셀로 생성
  final int selectedRowIndex;
  late List<Map<String, dynamic>> dataList;
  final Function(int) onCellPressed;
  final Function(int) onRowPressed;
  final List<Map<String, double>> sizedColumnList;

  @override
  State<DatasetGrid> createState() => _DatasetGridState();
}

class _DatasetGridState extends State<DatasetGrid> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  bool isAscending = true;
  int sortColumnIndex = 0;
  late DataGridController _dataGridController;
  late DataSource _dataSource;
  late List<Map<String, double>> _sizedColumnList;
  int _selectedRowIndex = -1;
  final double _headerRowHeight = 40;
  final double _rowRowHeight = 50;
  // int _firstVisibleIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedRowIndex = widget.selectedRowIndex;
    _dataGridController = DataGridController();

    _dataSource = DataSource(
      onBtnPressed,
      _selectedRowIndex,
      columnList: widget.columnList,
      dataList: widget.dataList,
      sortColumnIndex: sortColumnIndex,
      sortDirection:
          isAscending
              ? DataGridSortDirection.ascending
              : DataGridSortDirection.descending,
    );
    _sizedColumnList = widget.sizedColumnList;

    _verticalController.addListener(() {
      debugPrint('Vertical Scroll: ${_verticalController.offset}');
      if (_selectedRowIndex > -1) {
        widget.onRowPressed(_selectedRowIndex + 1); // +1 to adjust for header row
      }
    });
  }

  void onBtnPressed(int nRowIndex) {
    debugPrint('onBtnPressed $nRowIndex');
    widget.onRowPressed(nRowIndex);
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _selectedRowIndex = widget.selectedRowIndex;
    _dataSource = DataSource(
      onBtnPressed,
      _selectedRowIndex,
      columnList: widget.columnList,
      dataList: widget.dataList,
      sortColumnIndex: sortColumnIndex,
      sortDirection:
          isAscending
              ? DataGridSortDirection.ascending
              : DataGridSortDirection.descending,
    );
    return _dataSource.rows.isNotEmpty && widget.columnList.isNotEmpty
        ? SfDataGridTheme(
          data: const SfDataGridThemeData(
            headerColor: Color(0xff34b5a3),
            headerHoverColor: Color.fromARGB(255, 158, 176, 190),
            // columnResizeIndicatorColor: Theme.of(context).primaryColor,
            columnResizeIndicatorColor: Colors.blue,
            gridLineColor: Color(0xffe4e7f7),
            gridLineStrokeWidth: 1.0,
            // selectionColor: Colors.pinkAccent,
          ),
          child: SfDataGrid(
            allowColumnsResizing: true,
            columnResizeMode: ColumnResizeMode.onResize,
            onColumnResizeUpdate: (ColumnResizeUpdateDetails args) {
              setState(() {
                if (args.column.columnName == 'orderId') {
                  // _orderIdColumnWidth = args.width;
                }
              });
              return true;
            },
            controller: _dataGridController,
            verticalScrollController: _verticalController,
            horizontalScrollController: _horizontalController,
            source: _dataSource,
            columns: _createColumns(widget.columnList[0]),
            headerRowHeight: _headerRowHeight,
            rowHeight: _rowRowHeight,
            allowSorting: true,
            // columnWidthMode: ColumnWidthMode.fill,
            gridLinesVisibility: GridLinesVisibility.none,
            headerGridLinesVisibility: GridLinesVisibility.none,
            // onCellTap 이벤트 핸들러
            onCellTap: (DataGridCellTapDetails details) {
              if (details.rowColumnIndex.rowIndex == 0) {
                sortColumnIndex = details.rowColumnIndex.columnIndex;
                isAscending = !isAscending; // 정렬 방향 토글

                debugPrint('onCellTap $sortColumnIndex');

                // _dataSource.rows.sort(
                //   (a, b) => a
                //       .getCells()[sortColumnIndex]
                //       .value
                //       .toString()
                //       .compareTo(b.getCells()[sortColumnIndex].value.toString()),
                // );

                // _dataSource.onSort(sortColumnIndex);
              } else {}
            },
            selectionMode: SelectionMode.single,
            onSelectionChanged: (
              List<DataGridRow> addedRows,
              List<DataGridRow> removedRows,
            ) {
              int newRowIndex = -1;

              //변경된 로우 이벤트...
              if (addedRows.isNotEmpty) {
                newRowIndex = _dataSource.rows.indexOf(addedRows.first);
              }
              _selectedRowIndex = newRowIndex;
              widget.onRowPressed(_selectedRowIndex + 1); // +1 to adjust for header row
            },
          ),
        )
        : const Center(child: Text('No data available'));
  }

  double _columnSize(String key) {
    double dColumnSize = 0.0;
    for (var map in _sizedColumnList) {
      if (map.containsKey(key)) {
        dColumnSize = map[key] as double;
      }
    }
    return dColumnSize;
  }

  List<GridColumn> _createColumns(Map<String, dynamic> data) {
    return data.keys.map((key) {
      return GridColumn(
        // columnName: data[key],
        columnName: key, // ← 이거로 변경!
        columnWidthMode:
            key == 'NO' ? ColumnWidthMode.fitByColumnName : ColumnWidthMode.fill,
        minimumWidth: _columnSize(key),
        label: Container(
          // padding: const EdgeInsets.all(8.0),
          alignment: Alignment.center,
          child: Text(
            style: const TextStyle(
              fontFamily: AppTheme.font,
              color: Color(0xffffffff),
              fontSize: 20,
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.normal,
            ),
            key,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }).toList();
  }
}

class DataSource extends DataGridSource {
  DataSource(
    this.onBtnPressed,
    this.selectedRowIndex, {
    required List<Map<String, dynamic>> dataList,
    required List<Map<String, dynamic>> columnList,
    int sortColumnIndex = 0,
    DataGridSortDirection sortDirection = DataGridSortDirection.ascending,
  }) {
    dataGridRows =
        dataList.map<DataGridRow>((data) {
          return DataGridRow(
            cells:
                columnList[0].values.map<DataGridCell<dynamic>>((key) {
                  return DataGridCell<dynamic>(columnName: key, value: data[key]);
                }).toList(),
          );
        }).toList();
    onSort(sortColumnIndex, sortDirection);
  }
  int selectedRowIndex;
  Function(int) onBtnPressed;

  Future<void> onSort(int sortColumnIndex, DataGridSortDirection sortDirection) async {
    debugPrint('onSort: column=$sortColumnIndex');
    // _products.sort((a, b) => sortDirection == DataGridSortDirection.ascending
    //       ? a.stock.compareTo(b.stock)
    //       : b.stock.compareTo(a.stock));
    dataGridRows.sort(
      (a, b) =>
          sortDirection == DataGridSortDirection.ascending
              ? a.getCells()[sortColumnIndex].value.toString().compareTo(
                b.getCells()[sortColumnIndex].value.toString(),
              )
              : b.getCells()[sortColumnIndex].value.toString().compareTo(
                a.getCells()[sortColumnIndex].value.toString(),
              ),
    );
    notifyListeners();
    return Future.value();
  }

  List<DataGridRow> dataGridRows = [];

  @override
  List<DataGridRow> get rows => dataGridRows;

  // @override
  // Future<void> onSortChange(GridColumn sortColumn, DataGridSortDirection sortDirection) async {
  //   // 1. 현재 정렬 상태 확인
  //   final currentSortColumn = sortColumn;
  //   final currentSortDirection = sortDirection;

  //   // 2. 정렬할 필드(컬럼 이름) 가져오기
  //   final String columnName = sortColumn.columnName;

  //   // 3. 기존 정렬과 같은 컬럼이면 정렬 방향 토글
  //   if (currentSortColumn.columnName == columnName) {
  //     sortDirection = currentSortDirection == DataGridSortDirection.ascending
  //         ? DataGridSortDirection.descending
  //         : DataGridSortDirection.ascending;
  //   } else {
  //     // 다른 컬럼이면 오름차순으로 초기화
  //     sortDirection = DataGridSortDirection.ascending;
  //   }

  //   // 정렬 컬럼 업데이트
  //   sortColumn = sortColumn;

  //   // 4. 실제 데이터 정렬 (여기서 _products를 정렬합니다!)
  //   if (columnName == 'id') {
  //     _products.sort((a, b) => sortDirection == DataGridSortDirection.ascending
  //         ? a.id.compareTo(b.id)
  //         : b.id.compareTo(a.id));
  //   } else if (columnName == 'name') {
  //     _products.sort((a, b) => sortDirection == DataGridSortDirection.ascending
  //         ? a.name.compareTo(b.name)
  //         : b.name.compareTo(a.name));
  //   } else if (columnName == 'price') {
  //     _products.sort((a, b) => sortDirection == DataGridSortDirection.ascending
  //         ? a.price.compareTo(b.price)
  //         : b.price.compareTo(a.price));
  //   } else if (columnName == 'stock') {
  //     _products.sort((a, b) => sortDirection == DataGridSortDirection.ascending
  //         ? a.stock.compareTo(b.stock)
  //         : b.stock.compareTo(a.stock));
  //   }

  //   // 5. 정렬된 _products를 기반으로 _dataGridRows를 다시 만듭니다.
  //   dataGridRows =
  //       dataList.map<DataGridRow>((data) {
  //         return DataGridRow(
  //           cells:
  //               columnList[0].values.map<DataGridCell<dynamic>>((key) {
  //                 return DataGridCell<dynamic>(
  //                   columnName: key,
  //                   value: data[key],
  //                 );
  //               }).toList(),
  //         );
  //       }).toList();

  //   // 6. 변경사항을 SfDataGrid에 알립니다. (가장 중요!)
  //   notifyListeners();
  // }

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    // int nRow = effectiveRows.indexOf(row);
    final int nRow = dataGridRows.indexOf(row);
    return DataGridRowAdapter(
      cells:
          row.getCells().map<Widget>((cell) {
            return Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.all(8.0),
              color:
                  nRow == selectedRowIndex
                      ? Colors.black
                      : nRow % 2 == 0
                      ? Colors.white
                      : const Color(0xfff5f5f5),
              child:
                  cell.columnName.toUpperCase().contains('BTN')
                      ? ElevatedButton(
                        onPressed: () => {onBtnPressed(nRow)},
                        style: ElevatedButton.styleFrom(
                          shadowColor: Colors.grey, // 그림자 색상
                          elevation: 1.0, // 그림자 깊이
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20.0,
                            vertical: 10.0,
                          ), // 패딩
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.0),
                          ), // 모양
                          visualDensity: VisualDensity.adaptivePlatformDensity, // 시각적 밀도
                          alignment: Alignment.center, // 정렬
                          animationDuration: const Duration(
                            milliseconds: 200,
                          ), // 애니메이션 지속 시간
                          enableFeedback: true, // 피드백 활성화
                          backgroundColor: Colors.blueAccent,
                        ),
                        child: Text(
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          cell.value.toString(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                      : Text(
                        style: TextStyle(
                          fontFamily: AppTheme.font,
                          color:
                              nRow == selectedRowIndex
                                  ? Colors.white
                                  : cell.columnName.toUpperCase().contains('REMAIN_SUM')
                                  ? const Color(0xff34b5a3)
                                  : const Color(0xff000000),
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.normal,
                        ),
                        cell.value.toString(),
                        overflow: TextOverflow.ellipsis,
                      ),
            );
          }).toList(),
    );
  }
}
