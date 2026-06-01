import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyraon_dpc_m/controllers/api_controller.dart';
import 'package:pyraon_dpc_m/util/encrypted_preferences.dart';

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthState {
  const AuthState({this.isLoggedIn = false});
  final bool isLoggedIn;
  AuthState copyWith({bool? isLoggedIn}) =>
      AuthState(isLoggedIn: isLoggedIn ?? this.isLoggedIn);
}

class AuthNotifier extends Notifier<AuthState> {
  static const _keyAccess = 'auth_access_token';
  static const _keyRefresh = 'auth_refresh_token';
  static const _keyLoginAt = 'auth_login_at';
  static const _keySavedId = 'auth_saved_id';

  // runApp 전 독립 사용 — Riverpod 밖에서 호출되므로 standalone 인스턴스 사용
  // 인터셉터 없이 순수 Dio 인스턴스를 사용한다.  로그인/토큰갱신 전용 엔드포인트에 사용
  static final _dio = ApiController.standalone();

  // runApp 전 init 결과를 임시 보관 — build() 호출 전에는 state에 쓸 수 없음
  bool _preBuiltIsLoggedIn = false;

  @override
  AuthState build() => AuthState(isLoggedIn: _preBuiltIsLoggedIn);

  /// runApp 전에 호출 — 저장된 세션 복원
  Future<void> initBeforeRun() async {
    final storedRefresh = await EncryptedPreferences.getDecryptedString(_keyRefresh);
    final loginAtSec = await EncryptedPreferences.getDecryptedInt(_keyLoginAt);

    if (storedRefresh == null || loginAtSec == null) return;

    final loginAt = DateTime.fromMillisecondsSinceEpoch(loginAtSec * 1000);
    if (DateTime.now().difference(loginAt).inMinutes >= 12 * 60) {
      log('[Auth] 세션 만료 — 토큰 삭제');
      await _clearTokens();
      return;
    }

    try {
      log('[Auth] 세션 복원 — 토큰 재발행');
      await _doRefreshAccessToken(storedRefresh);
      _preBuiltIsLoggedIn = true;
    } catch (e) {
      log('[Auth] 세션 복원 실패: $e');
      await _clearTokens();
    }
  }

  Future<Map<String, dynamic>> login({
    required String cmpyId,
    required String userId,
    required String userPw,
  }) async {
    final result = await _dio.postAsync(
      url: '/api/auth/login',
      body: {'cmpy_id': cmpyId, 'user_id': userId, 'user_pw': userPw},
      retryOn401: false,
    );
    if (result['code'] != 'SUCCESS') return result;

    log('result: ${result['code']} ${result['msg']}');
    await _extractAndStoreTokens(result);
    state = state.copyWith(isLoggedIn: true);

    return result;
  }

  Future<void> logout() async {
    await _clearTokens();
    state = state.copyWith(isLoggedIn: false);
  }

  // 저장된 세션 복원

  // 아이디 저장 불러오기기
  Future<String?> getSavedId() => EncryptedPreferences.getDecryptedString(_keySavedId);

  // 아이디 저장
  Future<void> setSavedId(String id) =>
      EncryptedPreferences.setEncryptedString(_keySavedId, id);

  // 아이디 삭제
  Future<void> clearSavedId() => EncryptedPreferences.remove(_keySavedId);

  // 액세스 토큰 불러오기
  Future<String?> getAccessToken() => EncryptedPreferences.getDecryptedString(_keyAccess);

  // 리프레시 토큰 재발행
  Future<String> refreshAccessToken() async {
    final storedRefresh = await EncryptedPreferences.getDecryptedString(_keyRefresh);
    //
    if (storedRefresh == null) {
      await logout();
      throw '세션이 만료됐습니다. 다시 로그인해주세요.';
    }
    try {
      log('토큰 재발행 시작');
      await _doRefreshAccessToken(storedRefresh);
      return await EncryptedPreferences.getDecryptedString(_keyAccess) ?? '';
    } catch (e) {
      log('[Auth] 토큰 재발행 실패 — 자동 로그아웃: $e');
      await logout();
      rethrow;
    }
  }

  // 리프레시 토큰 재발행
  Future<void> _doRefreshAccessToken(String refreshToken) async {
    final result = await _dio.postAsync(
      url: '/api/auth/repubToken',
      body: {'refreshToken': refreshToken},
      retryOn401: false,
    );

    log('토큰 재발행 결과: $result');
    // 토큰 추출 및 저장
    await _extractAndStoreTokens(result);
  }

  // 토큰 추출 및 저장
  Future<void> _extractAndStoreTokens(Map<String, dynamic> body) async {
    final item = (body['dataList'] as List).first as Map<String, dynamic>;
    await _storeTokens(item['accessToken'] as String, item['refreshToken'] as String);
  }

  // 토큰 저장
  Future<void> _storeTokens(String accessToken, String refreshToken) async {
    await EncryptedPreferences.setEncryptedString(_keyAccess, accessToken);
    await EncryptedPreferences.setEncryptedString(_keyRefresh, refreshToken);
    final epochSec = DateTime.now().millisecondsSinceEpoch ~/ 1000; // 초 단위로 변환
    await EncryptedPreferences.setEncryptedInt(_keyLoginAt, epochSec); // 저장
  }

  // 토큰 삭제
  Future<void> _clearTokens() async {
    await EncryptedPreferences.remove(_keyAccess);
    await EncryptedPreferences.remove(_keyRefresh);
    await EncryptedPreferences.remove(_keyLoginAt);
  }
}
