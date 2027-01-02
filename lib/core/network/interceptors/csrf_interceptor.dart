import 'package:dio/dio.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/core/network/api_routes.dart';
import 'package:monthra/core/network/models/csrf_token.dart';

/// The browser's half of the double-submit CSRF check (§6.3): every
/// POST/PATCH/PUT/DELETE carries `X-CSRF-Token`, sign-in and refresh
/// included, since the server checks any request with an `Origin`.
///
/// The token is the CSRF cookie's value ([_readCookie]), which every tab
/// shares. Without a readable cookie (a browser restart drops it) the token
/// comes from `GET /auth/csrf`, which sets it, and stays in memory: the
/// server does not bind it to the session, so a sign-in keeps it. After a
/// `403 csrf_invalid` (the server's secret rotated, say) the token is always
/// fetched again, and the refused call is sent again once.
///
/// Web only: native calls send no `Origin` and no cookie, so the server
/// does not ask them for the token.
class CsrfInterceptor extends Interceptor {
  new(this._dio, {required this._readCookie});

  static const header = 'x-csrf-token';
  static const _retried = 'monthra.csrfRetried';

  final Dio _dio;
  final Future<String?> Function() _readCookie;
  String? _token;
  Future<String>? _fetching;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!isMutating(options.method)) return handler.next(options);
    try {
      options.headers[header] = options.extra[_retried] == true
          ? await _renewed(options.headers[header])
          : await _current();
      handler.next(options);
    } on DioException catch (e) {
      handler.reject(e);
    } on Object catch (e, stack) {
      // A token answer the app cannot read.
      handler.reject(
        DioException(requestOptions: options, error: e, stackTrace: stack),
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final refused =
        err.response?.statusCode == 403 &&
        problemCodeOf(err) == ProblemCode.csrfInvalid.wire;
    if (!refused || options.extra[_retried] == true) {
      return handler.next(err);
    }
    options.extra[_retried] = true;
    try {
      handler.resolve(await _dio.fetch<Object?>(options));
    } on DioException catch (e) {
      // The second attempt went through every interceptor already.
      handler.reject(e);
    }
  }

  Future<String> _current() async {
    // Kept, so [_renewed] knows which token was the last one in use.
    final token = await _readCookie() ?? _token;
    if (token == null) return await _fetchOnce();
    _token = token;
    return token;
  }

  /// The token after the server refused [refused]: the one another call
  /// already fetched since, or a new one. Never the cookie as it is, which
  /// may be what was refused.
  Future<String> _renewed(Object? refused) {
    final token = _token;
    return token == null || token == refused
        ? _fetchOnce()
        : Future.value(token);
  }

  Future<String> _fetchOnce() =>
      _fetching ??= _fetch().whenComplete(() => _fetching = null);

  Future<String> _fetch() async {
    final response = await _dio.get<Map<String, Object?>>(ApiRoutes.csrf);
    final token = CsrfToken.fromJson(response.data ?? const {}).csrfToken;
    _token = token;
    return token;
  }
}
