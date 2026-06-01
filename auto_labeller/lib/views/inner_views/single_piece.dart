import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';
import 'package:pyraon_dpc_m/util/component/pluto_grid.dart';
import 'package:pyraon_dpc_m/views/widgets/ap_index.dart';

class SinglePieceView extends ConsumerStatefulWidget {
  const SinglePieceView({super.key});

  @override
  ConsumerState<SinglePieceView> createState() => _SinglePieceViewState();
}

class _SinglePieceViewState extends ConsumerState<SinglePieceView> {
  DateTime? _workDate = DateTime.now();
  final _workNoCtrl = TextEditingController(text: 'AP10001000101');
  final _barcodeCtrl = TextEditingController(text: '1234567890112');
  final String _workArea = '공용';
  final String _wo = '0001';
  final String _workSeq = '001';
  final String _cellNo = '01';
  int _target = 0;
  int _result = 0;
  String _alarm1 = '';
  String _alarm2 = '';
  String _hosu = '-';

  // 그리드 테스트 데이터
  static const _testData = [
    {
      'SEQ': '1',
      'EXP': '2026-05-27',
      'ENC': '-',
      'MED': 'N',
      'ITEM_CD': 'AP-10001',
      'LOT_NO': 'LOT250101A',
      'LOC_CD': 'A-01-01',
      'ITEM_NM': '설화수 자음생크림 60ml',
      'TGT_QTY': '10',
      'REAL_QTY': '9',
    },
    {
      'SEQ': '2',
      'EXP': '2026-05-27',
      'ENC': '-',
      'MED': 'N',
      'ITEM_CD': 'AP-10002',
      'LOT_NO': 'LOT250101B',
      'LOC_CD': 'A-01-02',
      'ITEM_NM': '라네즈 크림스킨 200ml',
      'TGT_QTY': '20',
      'REAL_QTY': '20',
    },
    {
      'SEQ': '3',
      'EXP': '2026-05-27',
      'ENC': '-',
      'MED': 'Y',
      'ITEM_CD': 'AP-10003',
      'LOT_NO': 'LOT250102A',
      'LOC_CD': 'B-02-01',
      'ITEM_NM': '헤라 UV 미스트 쿠션 15g',
      'TGT_QTY': '15',
      'REAL_QTY': '0',
    },
    {
      'SEQ': '4',
      'EXP': '2026-05-27',
      'ENC': '-',
      'MED': 'N',
      'ITEM_CD': 'AP-10004',
      'LOT_NO': 'LOT250102B',
      'LOC_CD': 'B-02-02',
      'ITEM_NM': '이니스프리 그린티 세럼 80ml',
      'TGT_QTY': '30',
      'REAL_QTY': '12',
    },
    {
      'SEQ': '5',
      'EXP': 'Y',
      'ENC': '-',
      'MED': 'N',
      'ITEM_CD': 'AP-10005',
      'LOT_NO': 'LOT250103A',
      'LOC_CD': 'C-03-01',
      'ITEM_NM': '에스쁘아 프로 테일러 파운데이션',
      'TGT_QTY': '8',
      'REAL_QTY': '8',
    },
  ];

  // 계산식 진행률 , 잔량
  int get _remaining => _target - _result;
  double get _progress => _target > 0 ? (_result / _target * 100) : 0;

  // 그리드 컨트롤러
  final _gridCtrl = ApGridController(idField: 'SEQ');

  // 그리드 컬럼
  final _columns = [
    ApPlutoColumn(title: 'No.', field: 'SEQ', width: 25),
    ApPlutoColumn(title: '사용기한', field: 'EXP', width: 20),
    ApPlutoColumn(title: '암호', field: 'ENC', width: 20),
    ApPlutoColumn(title: '의료기기', field: 'MED', width: 20),
    ApPlutoColumn(title: '제품코드', field: 'ITEM_CD', width: 110),
    ApPlutoColumn(title: '제품LOT번호', field: 'LOT_NO', width: 115),
    ApPlutoColumn(title: '로케이션', field: 'LOC_CD', width: 120),
    ApPlutoColumn(title: '제품명', field: 'ITEM_NM', width: 200),
    ApPlutoColumn(title: '대상', field: 'TGT_QTY', width: 60, align: Alignment.center),
    ApPlutoColumn(title: '실적', field: 'REAL_QTY', width: 60, align: Alignment.center),
  ];

  @override
  void dispose() {
    _workNoCtrl.dispose();
    _barcodeCtrl.dispose();
    _gridCtrl.dispose();
    super.dispose();
  }

  // 화면 초기화
  void _reset() {
    _workNoCtrl.text = '';
    _barcodeCtrl.text = '';
    setState(() {
      _workDate = DateTime.now();
      _target = 0;
      _result = 0;
      _alarm1 = '';
      _alarm2 = '';
      _hosu = '-';
    });
    _gridCtrl.clearGrid();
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
          _buildMiddleRow(),
          const SizedBox(height: 8),
          Expanded(child: _buildGridSection()),
          const SizedBox(height: 8),
          ApButton(
            text: '화면 초기화',
            type: ApButtonType.secondary,
            onPressed: _reset,
            width: 130,
          ),
        ],
      ),
    );
  }

  //  작업일자 + 요약 박스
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

  // 요약 박스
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

  // 2행 구조
  Widget _buildMiddleRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                child: _buildScanCard(
                  title: '작업 번호 스캔',
                  label: '스캔된 작업 번호',
                  controller: _workNoCtrl,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(child: _buildWorkInfoCard()),
            ],
          ),
        ),
        const SizedBox(height: 6),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                child: _buildScanCard(
                  title: '제품 코드 스캔',
                  label: '스캔된 제품 바코드',
                  controller: _barcodeCtrl,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(child: _buildAlarmCard()),
              const SizedBox(width: 6),
              SizedBox(width: 76, child: _buildHosuCard()),
            ],
          ),
        ),
      ],
    );
  }

  // 스캔 카드
  Widget _buildScanCard({
    required String title,
    required String label,
    required TextEditingController controller,
  }) {
    return ApCard(
      title: title,
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      width: 300,
      padding: const EdgeInsets.fromLTRB(10, 15, 10, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: AppTheme.textSmall.copyWith(color: AppTheme.grey600)),
          const SizedBox(height: 4),
          ApTextField(
            controller: controller,
            height: 40,
            fieldFontSize: 18,
            readOnly: true,
            fieldColor: AppTheme.red,
          ),
        ],
      ),
    );
  }

  // 작업 정보 카드
  Widget _buildWorkInfoCard() {
    return ApCard(
      title: '작업 정보',
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(10, 15, 10, 15),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(child: _infoRow('작업장', _workArea)),
              const SizedBox(width: 8),
              Expanded(child: _infoRow('작업차수', _workSeq)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _infoRow('W/O', _wo)),
              const SizedBox(width: 8),
              Expanded(child: _infoRow('셀번호', _cellNo)),
            ],
          ),
        ],
      ),
    );
  }

  // 정보 카드
  Widget _infoRow(String label, String value) {
    return ApTextField(
      label: label,
      labelWidth: 80,
      fieldWidth: 180,
      initialValue: value,
      height: 40,
      labelFontSize: 18,
      fieldFontSize: 18,
    );
  }

  // 알람 정보 카드
  Widget _buildAlarmCard() {
    return ApCard(
      title: '알람 정보',
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(10, 15, 10, 15),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [_alarmBox(_alarm1), const SizedBox(height: 6), _alarmBox(_alarm2)],
      ),
    );
  }

  // 알람 박스
  Widget _alarmBox(String text) {
    return Container(
      height: 35,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      alignment: Alignment.center,
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
    );
  }

  // 호수 카드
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

  /// 검품 대상 리스트 그리드
  Widget _buildGridSection() {
    return ApCard(
      title: '검품 대상 리스트',
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(8, 15, 8, 15),
      child: ApPlutoGridWidget(
        columns: _columns,
        rows: [],
        onLoaded: (e) {
          _gridCtrl.onLoaded(e.stateManager);
          _gridCtrl.setGridData(_testData, _columns);
          setState(() {
            // 대상 실적 계산
            // 리스트.fold(초기값, (누적값, 현재항목) => 다음누적값)
            _target = _testData.fold(0, (s, r) => s + int.parse(r['TGT_QTY']!));
            _result = _testData.fold(0, (s, r) => s + int.parse(r['REAL_QTY']!));

            // _target = 0;
            // _result = 0;
            // for (final r in _testData) {
            //   _target += int.tryParse(r['TGT_QTY'] ?? '') ?? 0;
            //   _result += int.tryParse(r['REAL_QTY'] ?? '') ?? 0;
            // }
          });
        },
        onSorted: (e) => _gridCtrl.restoreSelection(),
      ),
    );
  }
}
