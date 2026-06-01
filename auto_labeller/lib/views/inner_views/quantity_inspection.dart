import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';
import 'package:pyraon_dpc_m/views/widgets/ap_index.dart';

class QuantityInspectionView extends ConsumerStatefulWidget {
  const QuantityInspectionView({super.key});

  @override
  ConsumerState<QuantityInspectionView> createState() => _QuantityInspectionViewState();
}

class _QuantityInspectionViewState extends ConsumerState<QuantityInspectionView> {
  DateTime? _workDate = DateTime.now();
  final _boxNoCtrl = TextEditingController(text: '536917967261');
  final String _workArea = '공용';
  final String _wo = '0001';
  final String _workSeq = '001';
  final String _job = 'FFFF';
  int _target = 0;
  int _result = 0;
  String _alarm1 = '출고 취소';
  String _alarm2 = '무료선물포장';
  String _hosu = '28호';
  String _inputDisplay = '0';

  // 계산식 진행률 , 잔량
  int get _remaining => _target - _result;
  double get _progress => _target > 0 ? (_result / _target * 100) : 0;

  @override
  void dispose() {
    _boxNoCtrl.dispose();
    super.dispose();
  }

  // 화면 초기화
  void _reset() {
    _boxNoCtrl.text = '';
    setState(() {
      _workDate = DateTime.now();
      _target = 0;
      _result = 0;
      _alarm1 = '';
      _alarm2 = '';
      _hosu = '-';
      _inputDisplay = '0';
    });
  }

  // 키 누르면 처리
  void _onKeyPressed(String key) {
    setState(() {
      switch (key) {
        case 'C':
          _inputDisplay = '0';
        case '완료':
          // _result = int.tryParse(_inputDisplay) ?? 0;
          _inputDisplay = '0';
        default:
          if (_inputDisplay.length < 5) {
            _inputDisplay = _inputDisplay == '0' ? key : '$_inputDisplay$key';
          }
          break;
      }
    });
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
          _buildRow1(),
          const SizedBox(height: 6),
          _buildRow2(),
          const SizedBox(height: 8),
          Expanded(child: _buildQuantitySection()),
          const SizedBox(height: 8),
          _buildBottomButtons(),
        ],
      ),
    );
  }

  // 작업일자 + 요약 박스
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

  // 박스 바코드 스캔 + 작업 정보
  Widget _buildRow1() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildScanCard(title: '박스 바코드 스캔', label: '스캔된 박스 바코드', controller: _boxNoCtrl),
          const SizedBox(width: 6),
          Expanded(child: _buildWorkInfoCard()),
        ],
      ),
    );
  }

  // 알람 정보(가로 2개) + 호수
  Widget _buildRow2() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildAlarmCard()),
          const SizedBox(width: 6),
          SizedBox(width: 76, child: _buildHosuCard()),
        ],
      ),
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
      padding: const EdgeInsets.fromLTRB(10, 15, 10, 10),
      child: Row(
        children: [
          SizedBox(width: 200, child: _alarmBox(_alarm1, textColor: Colors.red)),
          const SizedBox(width: 6),
          Expanded(child: _alarmBox(_alarm2, textColor: Colors.lightGreenAccent)),
        ],
      ),
    );
  }

  // 알람 박스
  Widget _alarmBox(String text, {Color textColor = Colors.white}) {
    return Container(
      height: 35,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
      padding: const EdgeInsets.fromLTRB(6, 15, 6, 6),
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

  // 숫자 디스플레이 + 키패드
  Widget _buildQuantitySection() {
    return ApCard(
      title: '수량 검품',
      borderColor: AppTheme.grey300,
      hasShadow: false,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(8, 17, 8, 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildNumberDisplay()),
          const SizedBox(width: 6),
          Container(
            width: 250,
            decoration: const BoxDecoration(color: Colors.black),
            child: _buildNumberPad(),
          ),
        ],
      ),
    );
  }

  // 숫자 디스플레이
  Widget _buildNumberDisplay() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border.all(color: Colors.green, width: 5),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      alignment: Alignment.center,
      child: Text(
        _inputDisplay,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 120,
          fontWeight: FontWeight.bold,
          fontFamily: AppTheme.font,
        ),
      ),
    );
  }

  // 키패드
  Widget _buildNumberPad() {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['완료', '0', 'C'],
    ];

    return Column(
      children:
          rows
              .map(
                (row) => Expanded(
                  child: Row(
                    children:
                        row
                            .map(
                              (key) => Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: _keyButton(key),
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ),
              )
              .toList(),
    );

    // final rowWidgets = <Widget>[];
    // for (final row in rows) {
    //   // ['1','2','3'] 순서로 반복
    //   final buttonWidgets = <Widget>[];

    //   for (final key in row) {
    //     // '1', '2', '3' 순서로 반복
    //     buttonWidgets.add(
    //       Expanded(
    //         child: Padding(padding: const EdgeInsets.all(3), child: _keyButton(key)),
    //       ),
    //     );
    //   }

    //   rowWidgets.add(Expanded(child: Row(children: buttonWidgets)));
    // }

    // return Column(children: rowWidgets);
  }

  // 키 버튼
  Widget _keyButton(String key) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: () => _onKeyPressed(key),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFB39DDB),
          foregroundColor: Colors.black87,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusS),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          key,
          style: TextStyle(
            fontSize: key == '완료' ? 27 : 30,
            fontWeight: FontWeight.bold,
            fontFamily: AppTheme.font,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  // 하단 버튼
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
