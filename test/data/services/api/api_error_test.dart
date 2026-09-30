import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/data/services/api/api_error.dart';

DioException _http(int status, Object? body) {
  final req = RequestOptions(path: '/x');
  return DioException(requestOptions: req, response: Response(requestOptions: req, statusCode: status, data: body), type: DioExceptionType.badResponse);
}

void main() {
  test('reads the API error envelope, including field errors and requestId', () {
    final e = ApiError.fromDio(_http(422, {
      'error': {
        'code': 'validation',
        'message': 'Check the form.',
        'requestId': 'req_1',
        'details': {'fieldErrors': {'email': 'Enter a valid email.'}},
      },
    }));
    expect(e.code, 'validation');
    expect(e.message, 'Check the form.');
    expect(e.status, 422);
    expect(e.fieldErrors['email'], 'Enter a valid email.');
    expect(e.requestId, 'req_1');
  });

  test('no connection becomes the offline error the screens offer Retry for', () {
    final e = ApiError.fromDio(DioException(requestOptions: RequestOptions(path: '/x'), type: DioExceptionType.connectionError));
    expect(e.isOffline, isTrue);
  });

  test('a timeout is offline too', () {
    final e = ApiError.fromDio(DioException(requestOptions: RequestOptions(path: '/x'), type: DioExceptionType.receiveTimeout));
    expect(e.code, 'timeout');
    expect(e.isOffline, isTrue);
  });

  test('a response without the envelope still gives a safe message', () {
    final e = ApiError.fromDio(_http(500, 'Internal Server Error'));
    expect(e.status, 500);
    expect(e.message, isNotEmpty);
    expect(e.isUnauthorized, isFalse);
  });
}
