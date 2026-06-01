import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/biz_controller.dart';
import '../../theme/app_theme.dart';
import '../widgets/ap_index.dart';

class ScreenSample extends ConsumerStatefulWidget {
  const ScreenSample({super.key});

  @override
  ConsumerState<ScreenSample> createState() => _ScreenSampleState();
}

class _ScreenSampleState extends ConsumerState<ScreenSample> {
  bool _isLoading = false;
  bool _isRoleLoading = false;

  final TextEditingController _textController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _textAreaController = TextEditingController();
  final TextEditingController _roleResultController = TextEditingController();

  String? _selectedCategory;
  String _selectedGender = 'male';
  String _selectedDirection = 'horizontal';

  DateTime? _selectedDate;

  @override
  void dispose() {
    _textController.dispose();
    _passwordController.dispose();
    _textAreaController.dispose();
    _roleResultController.dispose();
    super.dispose();
  }

  Future<void> _fetchRole() async {
    if (_isRoleLoading) return;
    setState(() => _isRoleLoading = true);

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
      final list = result['dataList'] as List<Map<String, dynamic>>;
      if (list.isNotEmpty) {
        _roleResultController.text = list[0]['ROLE_NM']?.toString() ?? '';
      }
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

    if (mounted) setState(() => _isRoleLoading = false);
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
              height: 30,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Text('스크린 샘플 ', style: AppTheme.textLarge),
                ],
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppTheme.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ===== API 조회 예시 =====
                    _sectionTitle('API 조회 예시 (searchRole → 첫 번째 roleNm)'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ApButton(
                          text: '조회',
                          isLoading: _isRoleLoading,
                          onPressed: _isRoleLoading ? null : _fetchRole,
                          width: 100,
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 300,
                          child: ApTextField(
                            hint: '조회 결과가 여기에 표시됩니다',
                            controller: _roleResultController,
                            readOnly: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    _sectionTitle('ApButton'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        ApButton(text: 'Primary', onPressed: () {}),
                        ApButton(
                          text: 'Secondary',
                          type: ApButtonType.secondary,
                          onPressed: () {},
                        ),
                        ApButton(
                          text: 'Danger',
                          type: ApButtonType.danger,
                          onPressed: () {},
                        ),
                        ApButton(
                          text: 'Success',
                          type: ApButtonType.success,
                          onPressed: () {},
                        ),
                        const ApButton(text: 'Disabled'),
                        ApButton(text: 'Loading', isLoading: true, onPressed: () {}),
                        ApButton(text: '아이콘', icon: Icons.save, onPressed: () {}),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle('Text'),
                    Row(
                      children: [
                        Text('TextLargeBold', style: AppTheme.textLargeBold),
                        Text('TextLarge', style: AppTheme.textLarge),
                        Text('TextMedium', style: AppTheme.textMedium),
                        Text('TextMediumBold', style: AppTheme.textMediumBold),
                        Text('TextSmall', style: AppTheme.textSmall),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle('ApTextField'),
                    const SizedBox(height: 12),
                    ApTextField(
                      label: '일반 입력',
                      hint: '텍스트를 입력하세요',
                      controller: _textController,
                      labelWidth: 80,
                    ),
                    const SizedBox(height: 12),
                    ApTextField(
                      label: '비밀번호',
                      type: ApTextFieldType.password,
                      hint: '비밀번호를 입력하세요',
                      controller: _passwordController,
                      labelWidth: 80,
                    ),
                    const SizedBox(height: 12),
                    const ApTextField(
                      label: '비활성화',
                      hint: '비활성화된 필드',
                      enabled: false,
                      labelWidth: 80,
                    ),
                    const SizedBox(height: 24),

                    const ApTextField(type: ApTextFieldType.number, hint: '라벨 없는 Input'),

                    TextField(
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                        ),
                        hintText: "Widget을 쓰지 않은 TextField AppTheme 의존",
                      ),
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle('ApCard'),
                    const SizedBox(height: 12),
                    ApCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('기본 카드', style: AppTheme.textLarge),
                          const SizedBox(height: 8),
                          Text(
                            '그림자와 둥근 모서리를 가진 기본 카드 스타일입니다.',
                            style: AppTheme.textMedium,
                          ),
                        ],
                      ),
                    ),
                    ApCard(
                      borderColor: AppTheme.primaryColor,
                      backgroundColor: AppTheme.grey50,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: AppTheme.primaryColor,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '테두리 카드 — borderColor, backgroundColor 커스터마이즈 가능',
                              style: AppTheme.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ===== ApComboBox =====
                    _sectionTitle('ApComboBox'),
                    const SizedBox(height: 12),
                    ApComboBox<String>(
                      hint: '라벨 없는 ComboBox',
                      width: 300,
                      value: null,
                      onChanged: (v) => debugPrint('ComboBox value: $v'),
                      items: const [
                        ApComboItem(value: 'fruit', label: '과일'),
                        ApComboItem(value: 'vegetable', label: '채소'),
                        ApComboItem(value: 'meat', label: '육류'),
                        ApComboItem(value: 'dairy', label: '유제품'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ApComboBox<String>(
                          label: '카테고리',
                          labelWidth: 80,
                          hint: '선택하세요',
                          width: 400,
                          value: _selectedCategory,
                          onChanged: (v) => setState(() => _selectedCategory = v),
                          items: const [
                            ApComboItem(value: 'fruit', label: '과일'),
                            ApComboItem(value: 'vegetable', label: '채소'),
                            ApComboItem(value: 'meat', label: '육류'),
                            ApComboItem(value: 'dairy', label: '유제품'),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Text(_selectedCategory ?? '', style: AppTheme.textLargeBold),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const ApComboBox<String>(
                      label: '비활성화',
                      labelWidth: 80,
                      width: 400,
                      hint: '선택 불가',
                      enabled: false,
                      items: [ApComboItem(value: 'a', label: '항목 A')],
                    ),
                    const SizedBox(height: 24),

                    // ===== ApRadioGroup =====
                    _sectionTitle('ApRadioGroup'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ApRadioGroup<String>(
                          label: '성별',
                          labelWidth: 80,
                          value: _selectedGender,
                          onChanged: (v) => setState(() => _selectedGender = v),
                          items: const [
                            ApRadioItem(value: 'male', label: '남성'),
                            ApRadioItem(value: 'female', label: '여성'),
                            ApRadioItem(value: 'other', label: '기타'),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Text(_selectedGender, style: AppTheme.textLargeBold),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ApRadioGroup<String>(
                          label: '방향 (세로)',
                          labelWidth: 100,
                          direction: Axis.vertical,
                          value: _selectedDirection,
                          onChanged: (v) => setState(() => _selectedDirection = v),
                          items: const [
                            ApRadioItem(value: 'horizontal', label: '가로 배치'),
                            ApRadioItem(value: 'vertical', label: '세로 배치'),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Text(_selectedDirection, style: AppTheme.textLargeBold),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ApRadioGroup<String>(
                      label: '비활성화',
                      labelWidth: 80,
                      enabled: false,
                      value: 'a',
                      onChanged: (_) {},
                      items: const [
                        ApRadioItem(value: 'a', label: '선택 A'),
                        ApRadioItem(value: 'b', label: '선택 B'),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ===== ApTextArea =====
                    _sectionTitle('ApTextArea'),
                    const SizedBox(height: 12),
                    ApTextArea(
                      height: 100,
                      label: '기본',
                      labelWidth: 80,
                      hint: '내용을 입력하세요',
                      controller: _textAreaController,
                    ),
                    const SizedBox(height: 12),
                    const ApTextArea(
                      height: 100,
                      label: '글자수 제한',
                      labelWidth: 100,
                      hint: '최대 200자까지 입력 가능합니다',
                      maxLength: 200,
                      minLines: 4,
                      maxLines: 8,
                    ),
                    const SizedBox(height: 12),
                    const ApTextArea(
                      label: '비활성화',
                      labelWidth: 80,
                      height: 100,
                      initialValue: '수정할 수 없는 내용입니다.',
                      enabled: false,
                    ),
                    const SizedBox(height: 12),
                    const ApTextArea(hint: '라벨 없는 TextArea', height: 100),
                    const SizedBox(height: 24),

                    // ===== ApDatePicker =====
                    _sectionTitle('ApDatePicker'),
                    const SizedBox(height: 12),
                    ApDatePicker(
                      label: '날짜 선택',
                      labelWidth: 80,
                      width: 400,
                      value: _selectedDate,
                      onChanged: (v) => setState(() => _selectedDate = v),
                    ),
                    const SizedBox(height: 12),
                    ApDatePicker(
                      label: '포맷 변경',
                      labelWidth: 80,
                      width: 400,
                      format: 'yyyy년 MM월 dd일',
                      hint: '날짜를 선택하세요',
                      value: _selectedDate,
                      onChanged: (v) => setState(() => _selectedDate = v),
                    ),
                    const SizedBox(height: 12),
                    ApDatePicker(
                      label: '비활성화',
                      labelWidth: 80,
                      width: 400,
                      enabled: false,
                      value: DateTime(2024, 6, 15),
                    ),
                    const SizedBox(height: 12),
                    const ApDatePicker(hint: '라벨 없는 DatePicker', width: 300),
                    const SizedBox(height: 24),

                    _sectionTitle('CommonAlertDialog'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        ApButton(
                          text: '확인 다이얼로그',
                          icon: Icons.info_outline,
                          onPressed: () async {
                            final result = await ApAlertDialog.show(
                              context: context,
                              title: '알림',
                              message: '이것은 CommonAlertDialog 예시입니다.',
                              confirmText: '확인',
                              showCancelButton: false,
                            );
                            debugPrint('Dialog result: $result');
                          },
                        ),
                        ApButton(
                          text: '확인/취소 다이얼로그',
                          type: ApButtonType.secondary,
                          icon: Icons.help_outline,
                          onPressed: () async {
                            final result = await ApAlertDialog.show(
                              context: context,
                              title: '확인',
                              message: '이 작업을 진행하시겠습니까?',
                              confirmText: '진행',
                              cancelText: '취소',
                            );
                            debugPrint('Dialog result: $result');
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle('ApLoadingOverlay'),
                    const SizedBox(height: 12),
                    ApButton(
                      text: _isLoading ? '로딩 중지' : '로딩 시작 (2초)',
                      icon: _isLoading ? Icons.stop : Icons.play_arrow,
                      onPressed: () async {
                        setState(() => _isLoading = true);
                        await Future.delayed(const Duration(seconds: 2));
                        if (mounted) setState(() => _isLoading = false);
                      },
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle('AppTheme Colors'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _colorChip('Primary', AppTheme.primaryColor),
                        _colorChip('Error', AppTheme.errorColor),
                        _colorChip('Success', AppTheme.successColor),
                        _colorChip('Warning', AppTheme.warningColor),
                        _colorChip('Grey 400', AppTheme.grey400),
                        _colorChip('Grey 600', AppTheme.grey600),
                      ],
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // 좌우 분할
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.textLarge.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        Divider(color: AppTheme.primaryColor, thickness: 1.5, height: AppTheme.paddingS),
      ],
    );
  }

  Widget _colorChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Text(
        label,
        style: AppTheme.caption.copyWith(
          color: AppTheme.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
