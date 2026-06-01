import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_controller.dart';

/*
  apiServiceProvider 하나를 공유 → Dio 하나 공유 → AuthInterceptor 하나 공유 → Completer 하나로 전체 토큰 갱신 직렬화
  컨트롤러 생성시 ref.watch(apiServiceProvider) 사용하면 하나의 싱글톤톤

  final orderControllerProvider = Provider<OrderController>((ref) {
      return OrderController(ref.watch(apiServiceProvider));  // 이것만 하면 됨
  });
*/
final bizControllerProvider = Provider<BizController>((ref) {
  //ref.watch(apiServiceProvider)로 주입 → 자동으로 싱글톤 Dio 사용
  return BizController(ref.watch(apiServiceProvider));
});

class BizController {
  BizController(this._api);

  final ApiController _api;

  // 키워드 조회
  Future<Map<String, dynamic>> searchKwrd({
    required String mode,
    required String langCd,
    required String loginBfDataYn,
  }) async {
    // 테스트 API 사용 설정된 baseUrl 사용하지 않고 직접 입력 테스트 URL 사용
    final result = await _api.postAsync(
      url: '/pry/mod/getMsgMln.do',
      body: {'MODE': mode, 'LANG_CD': langCd, 'LOGIN_BF_DATA_YN': loginBfDataYn},
      baseUrl: 'http://168.126.28.36:8888',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'AKey': '3D4Z21~42Y7240~mjoYu!s',
      },
    );

    if (result['Code'] != '0') return result;
    return {
      ...result,
      'dataList': _api.parseList(result: result, dataListKey: 'dataList', key: 'LANG'),
      // 'dataList2': _api.parseList(result: result, dataListKey: 'dataList2', key: 'LANG'),
    };
  }

  // 역할 조회
  Future<Map<String, dynamic>> searchRole({
    required String mode,
    required String langCd,
    required String userId,
    required String useYn,
    required String cmpyId,
  }) async {
    final result = await _api.postAsync(
      url: '/pry/sys/sys1301S_R_01.do',
      body: {
        'MODE': mode,
        'LANG_CD': langCd,
        'USER_ID': userId,
        'USE_YN': useYn,
        'CMPY_ID': cmpyId,
      },
      baseUrl: 'http://168.126.28.36:8888',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'AKey': '3D4Z21~42Y7240~mjoYu!s',
      },
    );
    if (result['Code'] != '0') return result;
    return {
      ...result,
      'dataList': _api.parseList(
        result: result,
        key: 'SYS1301S',
        dataListKey: 'dataList',
      ),
    };
  }

  // 토큰 조회 확인
  Future<Map<String, dynamic>> checkToken() async {
    final result = await _api.postAsync(
      url: '/api/test/test',
      body: {'a': 'Y', 'B': 'N'},
    );

    if (result['code'] != '0') return result;
    return {
      ...result,
      'dataList1': _api.parseList(result: result, dataListKey: 'dataList1'),
    };
  }
}
