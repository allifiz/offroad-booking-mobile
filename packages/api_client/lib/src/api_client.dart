import 'package:dio/dio.dart';
import 'dart:typed_data';

import 'api_exception.dart';

typedef TokenReader = Future<String?> Function();
typedef UnauthorizedCallback = Future<void> Function();

class ApiClient {
  ApiClient({
    required String baseUrl,
    TokenReader? tokenReader,
    UnauthorizedCallback? onUnauthorized,
    Dio? dio,
  }) : _tokenReader = tokenReader,
       _onUnauthorized = onUnauthorized,
       _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenReader?.call();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenReader? _tokenReader;
  final UnauthorizedCallback? _onUnauthorized;

  Future<Map<String, dynamic>> get(String path) => _request('GET', path);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
  }) => _request('POST', path, data: data);

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, dynamic> fields = const {},
    required Map<String, ApiUpload> files,
  }) async {
    final formData = FormData.fromMap({
      ...fields,
      for (final entry in files.entries)
        entry.key: MultipartFile.fromBytes(
          entry.value.bytes,
          filename: entry.value.fileName,
        ),
    });
    return _request('POST', path, data: formData);
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? data,
  }) => _request('PATCH', path, data: data);

  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? data}) =>
      _request('PUT', path, data: data);

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? data,
  }) => _request('DELETE', path, data: data);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Object? data,
  }) async {
    try {
      final response = await _dio.request<Map<String, dynamic>>(
        path,
        data: data,
        options: Options(method: method),
      );
      return response.data ?? const {};
    } on DioException catch (error) {
      throw _mapException(error);
    }
  }

  ApiException _mapException(DioException error) {
    final status = error.response?.statusCode;
    final body = error.response?.data;
    final json = body is Map ? Map<String, dynamic>.from(body) : null;
    final message =
        status == 429
            ? _fallbackMessage(status)
            : json?['message']?.toString() ?? _fallbackMessage(status);
    final errors = <String, List<String>>{};
    final rawErrors = json?['errors'];
    if (rawErrors is Map) {
      for (final entry in rawErrors.entries) {
        final value = entry.value;
        errors[entry.key.toString()] =
            value is List
                ? value.map((item) => item.toString()).toList()
                : [value.toString()];
      }
    }

    final kind = switch (status) {
      401 => ApiErrorKind.unauthenticated,
      403 => ApiErrorKind.forbidden,
      404 => ApiErrorKind.notFound,
      422 => ApiErrorKind.validation,
      429 => ApiErrorKind.rateLimited,
      final code when code != null && code >= 500 => ApiErrorKind.server,
      null
          when error.type == DioExceptionType.connectionError ||
              error.type == DioExceptionType.connectionTimeout =>
        ApiErrorKind.network,
      _ => ApiErrorKind.unknown,
    };

    return ApiException(
      kind: kind,
      message: message,
      statusCode: status,
      fieldErrors: errors,
    );
  }

  String _fallbackMessage(int? status) => switch (status) {
    401 => 'Sesi Anda sudah berakhir. Silakan masuk kembali.',
    403 => 'Anda tidak memiliki akses untuk tindakan ini.',
    429 =>
      'Terlalu banyak percobaan. Tunggu sekitar satu menit, lalu kirim kembali.',
    final code when code != null && code >= 500 =>
      'Server sedang mengalami gangguan.',
    _ => 'Tidak dapat terhubung ke layanan.',
  };
}

class ApiUpload {
  const ApiUpload({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}
