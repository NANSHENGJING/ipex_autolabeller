import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyraon_dpc_m/controllers/auth_controller.dart';
import 'package:pyraon_dpc_m/provider/basic_info.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';
import 'package:pyraon_dpc_m/views/widgets/ap_login_text_field.dart';

class ReLoginDialog extends ConsumerStatefulWidget {
  const ReLoginDialog({super.key});

  @override
  ConsumerState<ReLoginDialog> createState() => _ReLoginDialogState();
}

class _ReLoginDialogState extends ConsumerState<ReLoginDialog> {
  static const _gradient = LinearGradient(
    colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  final _plantCtrl = TextEditingController();
  final _idCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final basicInfo = ref.read(basicInfoProvider);
    _plantCtrl.text = basicInfo.plant;
    _idCtrl.text = basicInfo.id;
  }

  @override
  void dispose() {
    _plantCtrl.dispose();
    _idCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_plantCtrl.text.trim().isEmpty ||
        _idCtrl.text.trim().isEmpty ||
        _pwCtrl.text.trim().isEmpty) {
      setState(() => _errorMessage = '모든 항목을 입력해주세요.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await ref
        .read(authNotifierProvider.notifier)
        .login(
          cmpyId: _plantCtrl.text.trim(),
          userId: _idCtrl.text.trim(),
          userPw: _pwCtrl.text.trim(),
        );

    if (!mounted) return;

    if (result['code'] == 'SUCCESS') {
      Navigator.pop(context);
    } else {
      setState(() {
        _isLoading = false;
        
        _errorMessage = result['Message'] ?? '로그인에 실패했습니다.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 420,
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
            boxShadow: [
              BoxShadow(
                color: AppTheme.black.withValues(alpha: 0.15),
                blurRadius: 40,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [_buildHeader(), _buildForm()],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
      decoration: const BoxDecoration(gradient: _gradient),
      child: Column(
        children: [
          Text('IPEX', style: AppTheme.textHeadline.copyWith(color: AppTheme.white)),
          const SizedBox(height: 4),
          Text(
            '세션이 만료되었습니다. 다시 로그인해주세요.',
            style: AppTheme.textSmall.copyWith(
              color: AppTheme.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ApLoginTextField(
            label: '회사코드',
            icon: Icons.business_outlined,
            controller: _plantCtrl,
            hint: '회사코드를 입력하세요',
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
          const SizedBox(height: 16),
          ApLoginTextField(
            label: '아이디',
            icon: Icons.person_outline,
            controller: _idCtrl,
            hint: '아이디를 입력하세요',
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
          const SizedBox(height: 16),
          ApLoginTextField(
            label: '비밀번호',
            icon: Icons.lock_outline,
            controller: _pwCtrl,
            isPassword: true,
            hint: '비밀번호를 입력하세요',
            onSubmitted: (_) => _login(),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: AppTheme.textSmall.copyWith(color: AppTheme.errorColor),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 20),
          _buildLoginButton(),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        gradient: _isLoading ? null : _gradient,
        color: _isLoading ? AppTheme.grey300 : null,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow:
            _isLoading
                ? null
                : [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          onTap: _isLoading ? null : _login,
          child: Center(
            child: Text(
              _isLoading ? '로그인 중...' : '로그인',
              style: AppTheme.textLarge.copyWith(color: AppTheme.white),
            ),
          ),
        ),
      ),
    );
  }
}
