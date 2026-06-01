import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';
import 'package:pyraon_dpc_m/util/component/pluto_grid.dart';
import 'package:pyraon_dpc_m/views/widgets/ap_index.dart';

class StatusManageView extends ConsumerStatefulWidget {
  const StatusManageView({super.key});

  @override
  ConsumerState<StatusManageView> createState() => _StatusManageViewState();
}

class _StatusManageViewState extends ConsumerState<StatusManageView> {
  DateTime? _workDate = DateTime.now();
  final _boxNoCtrl = TextEditingController(text: '536917967261');
  int _target = 0;
  int _result = 0;
  String _alarm1 = '출고 취소';
  String _alarm2 = '무료선물포장,유료선물포장';
  String _hosu = '28호';

  int get _remaining => _target - _result;
  double get _progress => _target > 0 ? (_result / _target * 100) : 0;

  // JOB 내역 그리드
  final _jobGridCtrl = ApGridController(idField: 'SEQ');
  final _jobColumns = [
    ApPlutoColumn(title: 'No.', field: 'SEQ', width: 30, align: Alignment.center),
    ApPlutoColumn(title: '차수', field: 'WORK_SEQ', width: 30),
    ApPlutoColumn(title: 'W/O', field: 'WO', width: 30),
    ApPlutoColumn(title: 'JOB', field: 'JOB', width: 30),
    ApPlutoColumn(title: '진행상태', field: 'STATUS'),
    ApPlutoColumn(title: '검품시작', field: 'START_DT', width: 60),
    ApPlutoColumn(title: '검품종료', field: 'END_DT', width: 60),
    ApPlutoColumn(title: '검품자', field: 'WORKER'),
    ApPlutoColumn(title: '검품설비', field: 'EQUIP', width: 60),
    ApPlutoColumn(title: 'C', field: 'C_CNT', width: 20, align: Alignment.center),
    ApPlutoColumn(title: '박스번호', field: 'BOX_NO', width: 90),
  ];

  static const _jobTestData = [
    {
      'SEQ': '1',
      'WORK_SEQ': '001',
      'WO': '0001',
      'JOB': 'FFFF',
      'STATUS': '검품완료',
      'START_DT': '2026-05-20 00:00:00',
      'END_DT': '2026-05-20 00:00:00',
      'WORKER': '홍길동',
      'EQUIP': 'B2C 검품_01번',
      'C_CNT': '1',
      'BOX_NO': 'BA01JAR9553607',
    },
  ];

  // 재품 내역 그리드
  final _itemGridCtrl = ApGridController(idField: 'SEQ');
  final _itemColumns = [
    ApPlutoColumn(title: 'No.', field: 'SEQ', width: 40),
    ApPlutoColumn(title: '사용기한', field: 'EXP_YN', width: 72),
    ApPlutoColumn(title: '암호', field: 'ENC_YN', width: 55),
    ApPlutoColumn(title: '의료기기', field: 'MED_YN', width: 68),
    ApPlutoColumn(title: '제품코드', field: 'ITEM_CD', width: 110),
    ApPlutoColumn(title: '제품LOT번호', field: 'LOT_NO', width: 115),
    ApPlutoColumn(title: '로케이션', field: 'LOC_CD', width: 120),
    ApPlutoColumn(title: '제품명', field: 'ITEM_NM', width: 180),
    ApPlutoColumn(title: '대상', field: 'TGT_QTY', width: 55, align: Alignment.center),
    ApPlutoColumn(title: '실적', field: 'REAL_QTY', width: 55, align: Alignment.center),
    ApPlutoColumn(title: '결품', field: 'DEFECT_QTY', width: 55, align: Alignment.center),
  ];

  static const _itemTestData = [
    {
      'SEQ': '1',
      'EXP_YN': 'Y',
      'ENC_YN': '-',
      'MED_YN': 'N',
      'ITEM_CD': '123451234',
      'LOT_NO': 'ZZZZZZ',
      'LOC_CD': 'ZZ-ZZ-ZZ-Z',
      'ITEM_NM': '설화수 자음생크림 60ml',
      'TGT_QTY': '10',
      'REAL_QTY': '10',
      'DEFECT_QTY': '0',
    },
    {
      'SEQ': '2',
      'EXP_YN': 'N',
      'ENC_YN': '-',
      'MED_YN': 'N',
      'ITEM_CD': 'AP-10002',
      'LOT_NO': 'LOT250101B',
      'LOC_CD': 'A-01-02',
      'ITEM_NM': '라네즈 크림스킨 200ml',
      'TGT_QTY': '20',
      'REAL_QTY': '18',
      'DEFECT_QTY': '2',
    },
    {
      'SEQ': '3',
      'EXP_YN': 'Y',
      'ENC_YN': '-',
      'MED_YN': 'Y',
      'ITEM_CD': 'AP-10003',
      'LOT_NO': 'LOT250102A',
      'LOC_CD': 'B-02-01',
      'ITEM_NM': '헤라 UV 미스트 쿠션 15g',
      'TGT_QTY': '15',
      'REAL_QTY': '15',
      'DEFECT_QTY': '0',
    },
    {
      'SEQ': '4',
      'EXP_YN': 'N',
      'ENC_YN': '-',
      'MED_YN': 'N',
      'ITEM_CD': 'AP-10004',
      'LOT_NO': 'LOT250102B',
      'LOC_CD': 'B-02-02',
      'ITEM_NM': '이니스프리 그린티 세럼 80ml',
      'TGT_QTY': '30',
      'REAL_QTY': '25',
      'DEFECT_QTY': '5',
    },
  ];

  @override
  void dispose() {
    _boxNoCtrl.dispose();
    _jobGridCtrl.dispose();
    _itemGridCtrl.dispose();
    super.dispose();
  }

  void _reset() {
    _boxNoCtrl.text = '';
    setState(() {
      _workDate = DateTime.now();
      _target = 0;
      _result = 0;
      _alarm1 = '';
      _alarm2 = '';
      _hosu = '-';
    });
    _jobGridCtrl.clearGrid();
    _itemGridCtrl.clearGrid();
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
          _buildScanAlarmRow(),
          const SizedBox(height: 8),
          _buildJobSection(),
          const SizedBox(height: 8),
          Expanded(child: _buildItemSection()),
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
        const SizedBox(width: 50),
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  _summaryBox('대상', isHeader: true),
                  _summaryBox('실적', isHeader: true),
                  _summaryBox('잔량', isHeader: true),
                  _summaryBox('진행율', isHeader: true),
                ],
              ),
              Row(
                children: [
                  _summaryBox('$_target', color: const Color(0xFFFFB200)),
                  _summaryBox('$_result', color: const Color(0xFF4CAF50)),
                  _summaryBox('$_remaining', color: const Color(0xFF00BCD4)),
                  _summaryBox('${_progress.toStringAsFixed(0)} %'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryBox(String text, {bool isHeader = false, Color? color}) {
    return Expanded(
      child: Container(
        height: 26,
        margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
        decoration: BoxDecoration(
          color: isHeader ? AppTheme.white : (color ?? AppTheme.white),
          border: Border.all(color: AppTheme.grey300, width: 0.5),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: AppTheme.textSmall.copyWith(
            fontWeight: isHeader ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // 박스 바코드 스캔 + 알람 정보 + 호수 (1행)
  Widget _buildScanAlarmRow() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildScanCard(),
          const SizedBox(width: 6),
          Expanded(child: _buildAlarmCard()),
          const SizedBox(width: 6),
          SizedBox(width: 76, child: _buildHosuCard()),
        ],
      ),
    );
  }

  Widget _buildScanCard() {
    return ApCard(
      title: '박스 바코드 스캔',
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      width: 300,
      padding: const EdgeInsets.fromLTRB(10, 15, 10, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('스캔된 박스 바코드', style: AppTheme.textSmall.copyWith(color: AppTheme.grey600)),
          const SizedBox(height: 4),
          ApTextField(
            controller: _boxNoCtrl,
            height: 40,
            fieldFontSize: 18,
            readOnly: true,
            fieldColor: AppTheme.red,
          ),
        ],
      ),
    );
  }

  Widget _buildAlarmCard() {
    return ApCard(
      title: '알람 정보',
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(10, 15, 10, 15),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _alarmBox(_alarm1, textColor: Colors.red),
          const SizedBox(height: 6),
          _alarmBox(_alarm2, textColor: Colors.lightGreenAccent),
        ],
      ),
    );
  }

  Widget _alarmBox(String text, {Color textColor = Colors.white}) {
    return Container(
      height: 35,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildHosuCard() {
    return ApCard(
      title: '호수',
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(6, 15, 6, 15),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(AppTheme.radiusS),
        ),
        alignment: Alignment.center,
        child: Text(
          _hosu,
          style: const TextStyle(
            color: Color(0xFFFFFF00),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // JOB 내역 (고정 높이) + 우측 박스번호 미니 그리드
  Widget _buildJobSection() {
    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ApCard(
              title: 'JOB 내역',
              borderColor: AppTheme.grey300,
              hasShadow: false,
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.fromLTRB(8, 15, 8, 8),
              child: ApPlutoGridWidget(
                columns: _jobColumns,
                rows: [],
                onLoaded: (e) {
                  _jobGridCtrl.onLoaded(e.stateManager);
                  _jobGridCtrl.setGridData(_jobTestData, _jobColumns);
                },
                onSorted: (e) => _jobGridCtrl.restoreSelection(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 재품 내역 (확장)
  Widget _buildItemSection() {
    return ApCard(
      title: '재품 내역',
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(8, 15, 8, 8),
      child: ApPlutoGridWidget(
        columns: _itemColumns,
        rows: [],
        onLoaded: (e) {
          _itemGridCtrl.onLoaded(e.stateManager);
          _itemGridCtrl.setGridData(_itemTestData, _itemColumns);
          setState(() {
            _target = _itemTestData.fold(
              0,
              (s, r) => s + (int.tryParse(r['TGT_QTY'] ?? '') ?? 0),
            );
            _result = _itemTestData.fold(
              0,
              (s, r) => s + (int.tryParse(r['REAL_QTY'] ?? '') ?? 0),
            );
          });
        },
        onSorted: (e) => _itemGridCtrl.restoreSelection(),
      ),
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
          text: '재 인쇄',
          type: ApButtonType.secondary,
          onPressed: () {},
          width: 130,
        ),
      ],
    );
  }
}
