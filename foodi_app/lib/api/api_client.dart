import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException(this.code, this.message, {this.status, this.fieldErrors = const {}});

  final String code, message;
  final int? status;
  final Map<String, String> fieldErrors;

  /// Vrai quand on ignore si le serveur a traité la requête.
  bool get isUncertain => status == null || status! >= 500;

  @override
  String toString() =>
      fieldErrors.isEmpty ? message : fieldErrors.values.join('\n');
}

class ApiClient {
  ApiClient(String baseUrl) {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (error, handler) {
        final status = error.response?.statusCode;
        final sentToken = error.requestOptions.headers['Authorization'];
        // Ignore les réponses tardives d'une ancienne session.
        if (status == 401 && token != null && sentToken == 'Bearer $token') {
          onSessionExpired?.call();
        }
        handler.next(error);
      },
    ));
  }

  late final Dio dio;
  String? token;
  void Function()? onSessionExpired;

  String get baseUrl => dio.options.baseUrl;
  set baseUrl(String value) => dio.options.baseUrl = value;

  String? resolveImage(String? url) {
    if (url == null || url.isEmpty) return null;
    return url.startsWith('http') ? url : '$baseUrl$url';
  }

  Future<dynamic> send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method, headers: headers),
      );
      return response.data;
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  ApiException _translate(DioException e) {
    final data = e.response?.data;
    final status = e.response?.statusCode;
    if (data is Map && data['message'] is String) {
      final fields = data['fieldErrors'];
      return ApiException(
        data['code']?.toString() ?? 'ERROR',
        data['message'] as String,
        status: status,
        fieldErrors: fields is Map
            ? fields.map((k, v) => MapEntry(k.toString(), v.toString()))
            : const {},
      );
    }
    if (status == null) {
      return ApiException('NETWORK', 'Serveur injoignable. Vérifiez votre connexion et '
          'l\'adresse de l\'API ($baseUrl).');
    }
    return ApiException('HTTP_$status', 'Erreur du serveur ($status).', status: status);
  }
}
