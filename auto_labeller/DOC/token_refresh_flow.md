# 토큰 자동 갱신 흐름

---

## 정상 요청 (토큰 유효)

```
화면에서 API 호출
    ↓
onRequest 인터셉터
    → _tokenGetter() 로 저장소에서 토큰 읽음
    → headers['Authorization'] = 'Bearer 토큰' 주입
    ↓
서버로 전송 → 정상 응답
    ↓
화면에 결과 전달
```

---

## 토큰 만료 (401) - 단일 요청

```
화면에서 API 호출
    ↓
onRequest 인터셉터 → 토큰 주입
    ↓
서버 → 401 응답 (토큰 만료)
    ↓
onError 인터셉터
    → statusCode == 401 확인
    → code == 'TOKEN_EXPIRED' 확인
    ↓
_ensureRefreshed() 호출
    → _refreshCompleter == null
    → Completer 생성 (_refreshCompleter = Completer())
    → _tokenRefresher() 실행
        → 서버에 /repubToken 요청
        → 새 토큰 받아서 저장소에 저장
    → _refreshCompleter!.complete()  ← 완료 신호
    → _refreshCompleter = null       ← 초기화
    ↓
_tokenGetter() 로 새 토큰 읽음
    → headers['Authorization'] = 'Bearer 새토큰'
    → extra['skipAuth'] = true  ← 재시도 시 인터셉터 건너뜀
    ↓
_dio.fetch(opts) → 서버에 원래 요청 재전송 → 정상 응답
    ↓
화면에 결과 전달
```

---

## 토큰 만료 (401) - 동시 요청 A, B, C

```
A, B, C 동시에 API 호출
    ↓
onRequest 인터셉터 → 각자 토큰 주입
    ↓
서버 → A, B, C 모두 401 응답
    ↓
onError 인터셉터 (A, B, C 각자 실행)

A 의 401 먼저 처리
    → _ensureRefreshed() 호출
    → _refreshCompleter == null
    → Completer 생성
    → 토큰 갱신 시작...

B 의 401 처리
    → _ensureRefreshed() 호출
    → _refreshCompleter != null  ← A가 이미 생성함
    → _refreshCompleter!.future 대기  ← 멈춤

C 의 401 처리
    → _ensureRefreshed() 호출
    → _refreshCompleter != null
    → _refreshCompleter!.future 대기  ← 멈춤

갱신 완료 (A)
    → _refreshCompleter!.complete()  ← 완료 신호 발사
    → B, C 멈췄던 곳 해제
    → _refreshCompleter = null

        ↓
A: _tokenGetter() → 새 토큰 → 재전송 → 서버 → 정상 응답
B: _tokenGetter() → 새 토큰 → 재전송 → 서버 → 정상 응답
C: _tokenGetter() → 새 토큰 → 재전송 → 서버 → 정상 응답
```

> 토큰 갱신은 **딱 1번만** 실행되고, 나머지 요청은 갱신 완료를 기다렸다가 새 토큰으로 재전송됩니다.

---

## 토큰 완전 무효 (INVALID_TOKEN)

```
서버 → 401 응답
    ↓
onError 인터셉터
    → code == 'INVALID_TOKEN' 확인
    → 갱신 시도 없이 _onInvalidToken() 호출
        → authNotifier.logout()
            → 저장소 토큰 삭제
            → isLoggedIn = false
        → await navigatorKey.currentState?.pushNamedAndRemoveUntil('/View0001', (route) => false);
            → 로그인 화면으로 이동
```

---

## Completer 역할 요약

```
Completer 생성  →  아직 완료 안 된 Future 를 만듦
.future 대기    →  complete() 신호 올 때까지 그 자리에서 멈춤
.complete()     →  대기 중인 모든 곳을 동시에 해제
.null 초기화    →  다음 갱신을 위해 리셋
```

---

