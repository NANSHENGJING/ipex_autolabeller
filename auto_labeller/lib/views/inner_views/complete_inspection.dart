import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';
import 'package:pyraon_dpc_m/util/component/pluto_grid.dart';
import 'package:pyraon_dpc_m/views/widgets/ap_index.dart';

class CompleteInspectionView extends ConsumerStatefulWidget {
  const CompleteInspectionView({super.key});

  @override
  ConsumerState<CompleteInspectionView> createState() => _CompleteInspectionViewState();
}

class _CompleteInspectionViewState extends ConsumerState<CompleteInspectionView> {
  DateTime? _workDate = DateTime.now();
  final _boxNoCtrl = TextEditingController(text: '536917967261');
  final _barcodeCtrl = TextEditingController(text: '1234567890112');
  final String _workArea = '공용';
  final String _wo = '0001';
  final String _workSeq = '001';
  final String _job = 'FFFF';
  int _target = 0;
  int _result = 0;
  String _alarm1 = '출고 취소';
  String _alarm2 = '무료선물포장,유료선물포장';
  String _hosu = '28호';

  //  계산식 진행률 , 잔량
  int get _remaining => _target - _result;
  double get _progress => _target > 0 ? (_result / _target * 100) : 0;

  // 그리드 컨트롤러
  final _gridCtrl = ApGridController(idField: 'SEQ');

  // 그리드 컬럼
  final _columns = [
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

  // 그리드 테스트 데이터
  static const _testData = [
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
    _barcodeCtrl.dispose();
    _gridCtrl.dispose();
    super.dispose();
  }

  // 화면 초기화
  void _reset() {
    _boxNoCtrl.text = '';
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
          _buildBottomButtons(),
        ],
      ),
    );
  }

  //  상단: 작업일자 + 요약 박스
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
              _buildScanCard(
                title: '박스 바코드 스캔',
                label: '스캔된 박스 바코드',
                controller: _boxNoCtrl,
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
              _buildScanCard(
                title: '제품 코드 스캔',
                label: '스캔된 제품 바코드',
                controller: _barcodeCtrl,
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
              Expanded(child: _infoRow('JOB', _job)),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _alarmBox(_alarm1, textColor: Colors.red),
          const SizedBox(height: 6),
          _alarmBox(_alarm2, textColor: Colors.lightGreenAccent),
        ],
      ),
    );
  }

  // 알람 박스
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

  // 검품 대상 리스트 그리드
  Widget _buildGridSection() {
    return ApCard(
      title: '검품 대상 리스트',
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(8, 15, 8, 8),
      child: ApPlutoGridWidget(
        columns: _columns,
        rows: [],
        onLoaded: (e) {
          _gridCtrl.onLoaded(e.stateManager);
          _gridCtrl.setGridData(_testData, _columns);
          setState(() {
            _target = _testData.fold(
              0,
              (s, r) => s + (int.tryParse(r['TGT_QTY'] ?? '') ?? 0),
            );
            _result = _testData.fold(
              0,
              (s, r) => s + (int.tryParse(r['REAL_QTY'] ?? '') ?? 0),
            );
          });
        },
        onSorted: (e) => _gridCtrl.restoreSelection(),
      ),
    );
  }

  //  하단 버튼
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
        ApButton(text: '재인쇄', type: ApButtonType.secondary, onPressed: () {}, width: 130),
        const SizedBox(width: 8),

        ApButton(
          text: '검품 완료',
          type: ApButtonType.secondary,
          onPressed: () {},
          width: 130,
        ),
        const Spacer(),
        ApButton(text: '결품 등록', type: ApButtonType.primary, onPressed: () {}, width: 130),
      ],
    );
  }
}
