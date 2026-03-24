import 'package:dio/dio.dart';
import 'storage.dart';

class Api {
  static const baseUrl = 'https://koreafreemarket.co.kr/api/v1';

  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await Storage.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // 토큰 만료 시 로그아웃
          await Storage.clearTokens();
        }
        handler.next(error);
      },
    ));

    return dio;
  }

  static final Dio dio = _createDio();

  // 로그인
  static Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await dio.post('/auth/login/', data: {
      'username': username,
      'password': password,
    });
    return res.data;
  }

  // 대시보드
  static Future<Map<String, dynamic>> getDashboard() async {
    final res = await dio.get('/dashboard/');
    return res.data;
  }

  // 스탯카드
  static Future<Map<String, dynamic>> getStatCards() async {
    final res = await dio.get('/stat-cards/');
    return res.data;
  }

  // 거래내역
  static Future<Map<String, dynamic>> getTransactions({int page = 1, String status = ''}) async {
    final params = <String, dynamic>{'page': page};
    if (status.isNotEmpty) params['status'] = status;
    final res = await dio.get('/transactions/', queryParameters: params);
    return res.data;
  }

  // 정산내역
  static Future<Map<String, dynamic>> getSettlements({int page = 1, String status = ''}) async {
    final params = <String, dynamic>{'page': page};
    if (status.isNotEmpty) params['status'] = status;
    final res = await dio.get('/settlements/', queryParameters: params);
    return res.data;
  }

  // 수기결제
  static Future<Map<String, dynamic>> keyinPay({
    required int amount,
    required String cardNo,
    required String expiry,
    required String pw2,
    required String birth,
    required String installment,
  }) async {
    // NicePay는 YYMM 순서 요구 — Flutter에서 MMYY로 입력받으므로 변환
    final expiryYYMM = expiry.length == 4
        ? expiry.substring(2) + expiry.substring(0, 2)
        : expiry;
    final res = await dio.post('/keyin/', data: {
      'amount':      amount,
      'card_no':     cardNo,
      'expiry':      expiryYYMM,
      'pw2':         pw2,
      'birth':       birth,
      'installment': installment,
    });
    return res.data;
  }
}
