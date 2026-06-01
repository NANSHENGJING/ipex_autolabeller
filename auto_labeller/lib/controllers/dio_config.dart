import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

// DIO 기본 설정값

class DioConfig {
  const DioConfig._();

  static const connectTimeout = Duration(seconds: 10); // 연결 시간 초과
  static const sendTimeout = Duration(seconds: 10); // 전송 시간 초과
  static const receiveTimeout = Duration(seconds: 30); // 수신 시간 초과

  /// 기본 설정값 반환
  static BaseOptions baseOptions({
    Duration? connectTimeout,
    Duration? sendTimeout,
    Duration? receiveTimeout,
    Map<String, dynamic>? headers,
  }) => BaseOptions(
    //retry count 포함 되어야 함
    connectTimeout: connectTimeout ?? DioConfig.connectTimeout, // 연결 시간 초과
    sendTimeout: sendTimeout ?? DioConfig.sendTimeout, // 전송 시간 초과
    receiveTimeout: receiveTimeout ?? DioConfig.receiveTimeout, // 수신 시간 초과
    headers: headers, // 헤더 설정
  );
}

typedef TokenGetter = Future<String?> Function();
typedef TokenRefresher = Future<String> Function();
typedef InvalidHandler = Future<void> Function();

/// 토큰 자동 주입 + 401 갱신/재시도 인터셉터.
/// 요청에 `extra: {'skipAuth': true}` 를 설정하면 토큰 주입·401 처리 모두 건너뜀.(로그인, 토큰 갱신 전용 엔드포인트에 사용)
class AuthInterceptor extends Interceptor {
  AuthInterceptor(
    this._dio, {
    TokenGetter? tokenGetter,
    TokenRefresher? tokenRefresher,
    InvalidHandler? onInvalidToken,
  }) : _tokenGetter = tokenGetter,
       _tokenRefresher = tokenRefresher,
       _onInvalidToken = onInvalidToken;
  final Dio _dio;
  final TokenGetter? _tokenGetter;
  final TokenRefresher? _tokenRefresher;
  final InvalidHandler? _onInvalidToken;

  // Completer : 비동기 작업의 완료를 관리하는 클래스
  Completer<void>? _refreshCompleter;

  /// 요청 전 토큰 주입 및 타임존 설정
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final timezone = await FlutterTimezone.getLocalTimezone();
    options.headers['X-Timezone'] = timezone.identifier;

    // 재시도 요청이면 토큰 주입 건너뜀
    if (options.extra['skipAuth'] == true) return handler.next(options);

    // 토큰 가져오기
    final token = await _tokenGetter?.call();
    // 토큰 주입
    if (token != null) options.headers['Authorization'] = 'Bearer $token';

    handler.next(options);
  }

  /// 에러 처리
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err); // 401 에러 아니면 다음 인터셉터 호출
    }
    if (err.requestOptions.extra['skipAuth'] == true) {
      return handler.next(err); // 재시도 건너뜀
    }

    // 401 에러 코드 추출
    final code = _extract401Code(err.response);
    final expired = code == 'TOKEN_EXPIRED' || code == 'ACCESS_TOKEN_EXPIRED';
    final invalid =
        code == 'INVALID_TOKEN' ||
        code == 'ACCESS_INVALID_TOKEN' ||
        code == 'REFRESH_INVALID_TOKEN' ||
        code == 'REFRESH_TOKEN_EXPIRED';

    if (expired && _tokenRefresher != null) {
      try {
        // 토큰 갱신 시도 컴플리터 생성
        await _ensureRefreshed(); // 토큰 갱신
        // 새로운 토큰 가져오기
        final newToken = await _tokenGetter?.call();

        // 재시도 요청 옵션 설정
        final opts =
            err
                .requestOptions // 기존 요청 옵션 복사 (파라미터 + 헤더)
              ..headers['Authorization'] =
                  'Bearer $newToken' // 새 토큰 교체
              ..extra['skipAuth'] = true; // 재시도가 인터셉터를 다시 타지 않도록

        // 요청 재시도
        return handler.resolve(await _dio.fetch(opts));
      } catch (_) {
        // 토큰 무효 처리
        await _onInvalidToken?.call();
        return handler.next(err);
      }
    }

    if (invalid) await _onInvalidToken?.call(); // 토큰 무효 처리
    handler.next(err); // 다음 인터셉터 호출
  }

  /// 동시에 여러 요청이 401을 받더라도 토큰 갱신은 한 번만 실행한다.
  Future<void> _ensureRefreshed() async {
    // 이미 토큰 갱신 중이면 대기  for await 문으로 대기 처리
    if (_refreshCompleter != null) return _refreshCompleter!.future;

    // completer 생성
    _refreshCompleter = Completer();
    try {
      // 토큰 갱신
      await _tokenRefresher!();
      // 대기 완료
      _refreshCompleter!.complete();
    } catch (e) {
      // 대기 완료 오류
      _refreshCompleter!.completeError(e);
      rethrow;
    } finally {
      // completer 초기화
      _refreshCompleter = null;
    }
  }

  /// 401 에러 코드 추출
  String? _extract401Code(Response? res) {
    try {
      final d = res?.data;
      return d is Map<String, dynamic> ? d['code'] as String? : null;
    } catch (_) {
      return null;
    }
  }
}

//  Debug Interceptor  (통신 로그 확인용)
class DebugInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final headers = Map<String, dynamic>.from(options.headers)
      ..updateAll((k, v) => k == 'Authorization' ? '***' : v);
    log('[→ ${options.method}] ${options.uri}');
    log('  headers: $headers');
    if (options.data != null) {
      try {
        log('  body: ${const JsonEncoder.withIndent('  ').convert(options.data)}');
      } catch (_) {
        log('  body: ${options.data}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response res, ResponseInterceptorHandler handler) {
    log('[← ${res.statusCode}] ${res.requestOptions.uri} ${res.data}');
    handler.next(res);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    log('[DIO ERROR] ${err.type}: ${err.message}');
    handler.next(err);
  }
}
