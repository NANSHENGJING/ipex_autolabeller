import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyraon_dpc_m/controllers/dio_config.dart';
import 'package:pyraon_dpc_m/util/logger.dart';

// ApiService
final apiServiceProvider = Provider<ApiController>((ref) {
  return ApiController(ref.watch(dioClientProvider));
});

// Providers
final dioClientProvider = Provider<Dio>((ref) {
  final dio = Dio(DioConfig.baseOptions());
  // init()으로 등록된 기본 헤더(AKey 등)를 요청마다 주입
  dio.interceptors.add(
    //InterceptorsWrapper 요청 전 후 처리를 담당하는 인터셉터
    InterceptorsWrapper(
      onRequest: (options, handler) {
        for (final entry in ApiController.defaultHeaders.entries) {
          // Content-Type 를 직접 설정하는 경우 자동으로 추가하지 않음
          if (entry.key.toLowerCase() == 'content-type') {
            final hasContentType = options.headers.keys.any(
              (k) => k.toLowerCase() == 'content-type',
            );

            // Content-Type 이 이미 있으면 추가하지 않음
            if (!hasContentType) options.contentType = entry.value;
          } else {
            options.headers.putIfAbsent(entry.key, () => entry.value);
          }
        }
        handler.next(options);
      },
    ),
  );
  dio.interceptors.add(
    AuthInterceptor(
      dio,
      // 클로저로 감싸 static 콜백의 최신값을 호출 시점에 읽음
      tokenGetter: () => ApiController._tokenGetter?.call() ?? Future.value(null),
      tokenRefresher: () => ApiController._tokenRefresher!(),
      onInvalidToken: () => ApiController._onInvalidToken?.call() ?? Future.value(),
    ),
  );
  if (!kReleaseMode) dio.interceptors.add(DebugInterceptor());
  return dio;
});

class ApiController {
  /// Riverpod 주입용
  ApiController(this._dio, {String? baseUrl}) : _baseUrl = baseUrl;

  /// runApp 전 독립 사용 (AuthNotifier 로그인·토큰갱신 전용).
  /// Auth 인터셉터 없이 순수 Dio 인스턴스를 사용한다.
  ApiController.standalone({
    String? baseUrl,
    Duration? timeout,
    Map<String, String>? headers,
  }) : _baseUrl = baseUrl,
       _dio = Dio(
         DioConfig.baseOptions(
           connectTimeout: timeout ?? _defaultTimeout,
           sendTimeout: timeout ?? _defaultTimeout,
           receiveTimeout: timeout ?? _defaultTimeout,
           headers: <String, dynamic>{..._defaultHeaders, ...?headers},
         ),
       );

  /// 전역 기본값 (init()으로 설정)
  static String _defaultBaseUrl = '';
  static Duration _defaultTimeout = const Duration(seconds: 15);
  static Map<String, String> _defaultHeaders = {};

  /// dioClientProvider 인터셉터에서 읽는 공개 접근자
  static Map<String, String> get defaultHeaders => Map.unmodifiable(_defaultHeaders);
  static String get defaultBaseUrl => _defaultBaseUrl;

  /// Auth 콜백 (main.dart에서 주입)
  static Future<String?> Function()? _tokenGetter;
  static Future<String> Function()? _tokenRefresher;
  static void Function(String)? _onSystemError;
  static Future<void> Function()? _onInvalidToken;

  final Dio _dio;
  final String? _baseUrl;

  //  초기화
  static void init({
    required String baseUrl,
    Duration? timeout,
    Map<String, String>? headers,
  }) {
    _defaultBaseUrl = baseUrl;
    if (timeout != null) _defaultTimeout = timeout;
    if (headers != null) _defaultHeaders = headers;
  }

  /// 토큰 가져오기, 토큰 갱신 핸들러 설정
  static void setAuthCallbacks({
    required Future<String?> Function() tokenGetter,
    required Future<String> Function() tokenRefresher,
  }) {
    _tokenGetter = tokenGetter;
    _tokenRefresher = tokenRefresher;
  }

  /// 시스템 에러 핸들러 설정
  static void setSystemErrorHandler(void Function(String) handler) {
    _onSystemError = handler;
  }

  /// 토큰 무효 처리 핸들러 설정
  static void setInvalidTokenHandler(Future<void> Function() handler) {
    _onInvalidToken = handler;
  }

  /// GET 요청.
  /// retryOn401 = false 이면 토큰 주입 및 401 갱신·재시도를 건너뜀. 로그인, 토큰 갱신 전용 엔드포인트에 사용
  Future<Map<String, dynamic>> getAsync({
    required String url,
    Map<String, dynamic>? params,
    Map<String, String>? headers,
    bool retryOn401 = true,
    String baseUrl = '',
  }) async {
    try {
      final res = await _dio.get(
        _buildUrl(url, baseUrl),
        queryParameters: params,
        options: Options(headers: headers, extra: {'skipAuth': !retryOn401}),
      );
      return _parse(res);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  /// POST 요청.
  /// retryOn401 = false 이면 토큰 주입 및 401 갱신·재시도를 건너뜀. 로그인, 토큰 갱신 전용 엔드포인트에 사용
  Future<Map<String, dynamic>> postAsync({
    required String url,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool retryOn401 = true,
    String baseUrl = '',
  }) async {
    try {
      final res = await _dio.post(
        _buildUrl(url, baseUrl),
        data: body,
        options: Options(headers: headers, extra: {'skipAuth': !retryOn401}),
      );

      return _parse(res);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  /// URL 빌드
  String _buildUrl(String url, String baseUrl) =>
      url.startsWith('http')
          ? url
          : '${baseUrl.isNotEmpty ? baseUrl : _baseUrl ?? _defaultBaseUrl}$url';

  /// 응답 파싱
  Map<String, dynamic> _parse(Response res) {
    final data = res.data;
    return data is Map<String, dynamic>
        ? data
        : {'Code': '9999', 'Message': '알 수 없는 오류가 발생했습니다.', 'data': data};
  }

  /// 에러를 서버 응답과 동일한 구조로 반환 { Code, Message, dataList }
  Map<String, dynamic> _handleDioError(DioException e) {
    // 시스템 에러 처리
    if (e.type == DioExceptionType.badResponse) {
      final statusCode = e.response?.statusCode ?? 0;
      final msg = _extractMsg(e.response);
      AppLogger.e('[API] HTTP $statusCode - $msg');
      if (statusCode == 400) _onSystemError?.call(msg);

      return {'Code': '$statusCode', 'Message': msg, 'dataList': []};
    }

    // 네트워크 에러 처리
    final msg = switch (e.type) {
      DioExceptionType.connectionError => '서버에 연결할 수 없습니다. 네트워크를 확인해주세요.',
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => '요청 시간이 초과됐습니다.',
      _ => e.message ?? '알 수 없는 오류가 발생했습니다.',
    };
    return {'Code': '9999', 'Message': msg, 'dataList': []};
  }

  /// 에러 메시지 추출
  String _extractMsg(Response? res) {
    final d = res?.data;
    return d is Map<String, dynamic>
        ? (d['msg'] as String? ?? '${res?.statusCode}: ${res?.statusMessage}')
        : '${res?.statusCode}: ${res?.statusMessage}';
  }

  /// 응답 파싱 - 모델 관련한 데이터 파싱  구조 : { dataList: [ { KEY: [ {행 데이터} ] } ] }
  List<Map<String, dynamic>> parseList({
    required dynamic result,
    required String dataListKey,
    String? key,
  }) {
    final data = result as Map<String, dynamic>;
    final dataList = (data[dataListKey] as List?) ?? []; // 키를 파라미터로
    if (dataList.isEmpty) return [];
    if (key == null) {
      return dataList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return ((dataList[0] as Map)[key] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  // Model 전용 응답 파싱 - 모델 관련한 데이터 파싱
  List<T> parseModelList<T>({
    required dynamic result,
    String? key,
    required String dataListKey,
    required T Function(Map<String, dynamic>) fromMap,
  }) {
    return parseList(
      result: result,
      dataListKey: dataListKey,
      key: key,
    ).map(fromMap).toList();
  }
}


// 사용자 액션만 라스트 액션 저장 후 한시간 이상 되면 로그인 다이얼로그 띄우기
// 최초 로그인 시간 가지고 12 시간 이상이 되면 로그인 다이얼로그 띄우기
// 로그인 다이얼로그 후 12시간