import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';
import 'package:pyraon_dpc_m/util/component/pluto_grid.dart';
import 'package:pyraon_dpc_m/views/widgets/ap_index.dart';

class AddBoxView extends ConsumerStatefulWidget {
  const AddBoxView({super.key});

  @override
  ConsumerState<AddBoxView> createState() => _AddBoxViewState();
}

class _AddBoxViewState extends ConsumerState<AddBoxView> {
  DateTime? _workDate = DateTime.now();

  final String _workNm = 'I-DPC 프리미엄';
  final String _workSeq = '001';
  final String _wo = '0001';
  final String _job = 'FFFF';

  final String _boxNo = '01';
  final String _itemCd1 = '411115690';
  final String _itemCd2 = '8800260574202';
  final String _locCd = 'ZZ-ZZ-ZZ-Z';
  final String _lotNo = 'LOT123456';
  final String _itemNm = '오설록 티 베리에이션 오 6종\n(36입, 2025)';
  final int _qty = 1;

  final int _addBoxCount = 1;
  final int _statusDone = 1;
  final int _statusTotal = 2;

  final _origBoxCtrl = ApGridController(idField: 'GBN');
  final _origBoxColumns = [
    ApPlutoColumn(title: '구분', field: 'GBN', width: 60),
    ApPlutoColumn(title: '제품코드', field: 'ITEM_CD', width: 90),
    ApPlutoColumn(title: '제품명', field: 'ITEM_NM'),
    ApPlutoColumn(title: '수량', field: 'QTY', width: 50, align: Alignment.center),
    ApPlutoColumn(title: 'C1', field: 'C1_CNT', width: 40, align: Alignment.center),
    ApPlutoColumn(title: '로케이션', field: 'LOC_CD', width: 110),
    ApPlutoColumn(title: 'LOT번호', field: 'LOT_NO', width: 100),
  ];

  static const _origBoxTestData = [
    {
      'GBN': '원박스',
      'ITEM_CD': '123456789',
      'ITEM_NM': '롤리주얼 레디언스...',
      'QTY': '5',
      'C1_CNT': '1',
      'LOC_CD': 'ZZ-ZZ-ZZ-Z',
      'LOT_NO': 'LOT123456',
    },
  ];

  final _addBoxCtrl = ApGridController(idField: 'GBN');
  final _addBoxColumns = [
    ApPlutoColumn(title: '구분', field: 'GBN', width: 50),
    ApPlutoColumn(title: '제품코드', field: 'ITEM_CD', width: 90),
    ApPlutoColumn(title: '제품명', field: 'ITEM_NM'),
    ApPlutoColumn(title: '수량', field: 'QTY', width: 50, align: Alignment.center),
    ApPlutoColumn(title: 'C2', field: 'C2_CNT', width: 40, align: Alignment.center),
    ApPlutoColumn(title: '로케이션', field: 'LOC_CD', width: 110),
    ApPlutoColumn(title: 'LOT번호', field: 'LOT_NO', width: 100),
  ];

  static const _addBoxTestData = [
    {
      'GBN': '01',
      'ITEM_CD': '123456789',
      'ITEM_NM': '롤리주얼 레디언스...',
      'QTY': '5',
      'C2_CNT': '1',
      'LOC_CD': 'ZZ-ZZ-ZZ-Z',
      'LOT_NO': 'LOT123456',
    },
  ];

  final _statusCtrl = ApGridController(idField: 'BOX_GBN');
  final _statusColumns = [
    ApPlutoColumn(title: '박스구분', field: 'BOX_GBN', width: 70),
    ApPlutoColumn(title: '박스태그', field: 'BOX_TAG'),
    ApPlutoColumn(title: '현재상태', field: 'STATUS', width: 80),
  ];

  static const _statusTestData = [
    {'BOX_GBN': '원박스', 'BOX_TAG': '', 'STATUS': '검품완료'},
    {'BOX_GBN': '01', 'BOX_TAG': '', 'STATUS': '검품대기'},
  ];

  @override
  void dispose() {
    _origBoxCtrl.dispose();
    _addBoxCtrl.dispose();
    _statusCtrl.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() => _workDate = DateTime.now());
    _origBoxCtrl.clearGrid();
    _addBoxCtrl.clearGrid();
    _statusCtrl.clearGrid();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppTheme.baseWidth,
      height: AppTheme.baseHeight - 130,
      color: AppTheme.bgLight,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopRow(),
          const SizedBox(height: 8),
          Expanded(child: _buildUpperSection()),
          const SizedBox(height: 8),
          Expanded(child: _buildLowerSection()),
          const SizedBox(height: 8),
          _buildBottomButtons(),
        ],
      ),
    );
  }

  Widget _buildTopRow() {
    return Row(
      children: [
        ApDatePicker(
          label: '작업일자',
          value: _workDate,
          width: 300,
          onChanged: (d) => setState(() => _workDate = d),
        ),
        const SizedBox(width: 16),
        Text('작업정보', style: AppTheme.textSmall.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(width: 6),
        _infoBox(_workNm, width: 160),
        const SizedBox(width: 4),
        _infoBox(_workSeq, width: 55),
        const SizedBox(width: 4),
        _infoBox(_wo, width: 55),
        const SizedBox(width: 4),
        _infoBox(_job, width: 55),
      ],
    );
  }

  Widget _infoBox(String text, {double width = 100}) {
    return Container(
      width: width,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.white,
        border: Border.all(color: AppTheme.grey300, width: 0.5),
      ),
      child: Text(text, style: AppTheme.textSmall.copyWith(fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildUpperSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ApCard(
            title: '원박스 내역',
            expand: true,
            borderColor: AppTheme.grey300,
            hasShadow: false,
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.fromLTRB(8, 15, 8, 8),
            child: ApPlutoGridWidget(
              columns: _origBoxColumns,
              rows: [],
              onLoaded: (e) {
                _origBoxCtrl.onLoaded(e.stateManager);
                _origBoxCtrl.setGridData(_origBoxTestData, _origBoxColumns);
              },
              onSorted: (e) => _origBoxCtrl.restoreSelection(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: _buildProductInfoCard()),
      ],
    );
  }

  Widget _buildProductInfoCard() {
    return ApCard(
      title: '제품 정보',
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            children: [
              Expanded(
                child: ApTextField(
                  label: '박스번호',
                  labelWidth: 60,
                  labelColor: AppTheme.grey600,
                  initialValue: _boxNo,
                  readOnly: true,
                  height: 32,
                  primaryColor: AppTheme.grey300,
                  fieldFontSize: 15,
                  labelFontSize: 15,
                ),
              ),
              const SizedBox(width: 6),
              ApButton(
                text: '박스 추가',
                type: ApButtonType.primary,
                onPressed: () {},
                height: 32,
                width: 90,
                fontSize: 12,
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: ApTextField(
                  label: '제품코드',
                  labelWidth: 60,
                  labelColor: AppTheme.grey600,
                  initialValue: _itemCd1,
                  readOnly: true,
                  height: 32,
                  primaryColor: AppTheme.grey300,
                  fieldFontSize: 15,
                  labelFontSize: 15,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: ApTextField(
                  showLabel: false,
                  initialValue: _itemCd2,
                  readOnly: true,
                  height: 32,
                  primaryColor: AppTheme.grey300,
                  fieldFontSize: 15,
                  labelFontSize: 15,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: ApTextField(
                  label: '로케이션',
                  labelWidth: 60,
                  labelColor: AppTheme.grey600,
                  initialValue: _locCd,
                  readOnly: true,
                  height: 32,
                  primaryColor: AppTheme.grey300,
                  fieldFontSize: 15,
                  labelFontSize: 15,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: ApTextField(
                  showLabel: false,
                  initialValue: _lotNo,
                  readOnly: true,
                  height: 32,
                  primaryColor: AppTheme.grey300,
                  fieldFontSize: 15,
                  labelFontSize: 15,
                ),
              ),
            ],
          ),
          ApTextField(
            label: '제품명칭',
            labelWidth: 60,
            labelColor: AppTheme.grey600,
            initialValue: _itemNm,
            readOnly: true,
            maxLines: 2,
            primaryColor: AppTheme.grey300,
            fieldFontSize: 15,
            labelFontSize: 15,
          ),
          Row(
            children: [
              ApTextField(
                label: '수량',
                labelWidth: 60,
                labelColor: AppTheme.grey600,
                fieldWidth: 55,
                initialValue: '$_qty',
                readOnly: true,
                height: 32,
                fieldFontSize: 15,
                labelFontSize: 15,
              ),
              const SizedBox(width: 6),
              ApButton(
                text: '제품 추가',
                type: ApButtonType.primary,
                onPressed: () {},
                height: 36,
                width: 90,
                fontSize: 12,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLowerSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ApCard(
            title: '추가 박스 내역',
            borderColor: AppTheme.grey300,
            hasShadow: false,
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentGeometry.centerRight,
                  child: Text(
                    '추가 박스 수 : $_addBoxCount',
                    style: AppTheme.textSmall.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ApPlutoGridWidget(
                    columns: _addBoxColumns,
                    rows: [],
                    onLoaded: (e) {
                      _addBoxCtrl.onLoaded(e.stateManager);
                      _addBoxCtrl.setGridData(_addBoxTestData, _addBoxColumns);
                    },
                    onSorted: (e) => _addBoxCtrl.restoreSelection(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ApCard(
            title: '추가 박스 내역',
            expand: true,
            borderColor: AppTheme.grey300,
            hasShadow: false,
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentGeometry.centerRight,
                  child: Text(
                    '진행상태 : $_statusDone / $_statusTotal',
                    style: AppTheme.textSmall.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ApPlutoGridWidget(
                    columns: _statusColumns,
                    rows: [],
                    onLoaded: (e) {
                      _statusCtrl.onLoaded(e.stateManager);
                      _statusCtrl.setGridData(_statusTestData, _statusColumns);
                    },
                    onSorted: (e) => _statusCtrl.restoreSelection(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButtons() {
    return Row(
      children: [
        ApButton(
          text: '화면 초기화',
          type: ApButtonType.secondary,
          onPressed: _reset,
          width: 130,
        ),
        const SizedBox(width: 8),
        ApButton(
          text: '태그 발행',
          type: ApButtonType.secondary,
          onPressed: () {},
          width: 130,
        ),
        const SizedBox(width: 8),
        ApButton(text: '저장', type: ApButtonType.primary, onPressed: () {}, width: 130),
        const Spacer(),
        ApButton(text: '닫기', type: ApButtonType.secondary, onPressed: () {}, width: 130),
      ],
    );
  }
}
