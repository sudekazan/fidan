import 'package:dio/dio.dart';
import 'package:fidan/core/crash_reporting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nota yalnızca hatanın türü girer, iletisi girmez', () {
    expect(CrashReporting.describe(StateError('Sude')), 'StateError');
  });

  test('sunucu hatasında durum kodu görünür, adres görünmez', () {
    final request = RequestOptions(path: '/gizli-adres');
    final error = DioException(
      requestOptions: request,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: request, statusCode: 500),
    );
    expect(CrashReporting.describe(error), 'DioException badResponse 500');
  });

  test('Firebase kapalıyken not etmek hata vermez', () {
    expect(
      () => CrashReporting.log('Deneme', StateError('x')),
      returnsNormally,
    );
  });
}
