import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiClient {
  // Static so the many `ApiClient()` instances across pages share one
  // connection pool and one cache.
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.themoviedb.org/3',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Authorization': 'Bearer ${dotenv.env['TMDB_API_ACCESS_TOKEN']}',
        'Content-Type': 'application/json;charset=utf-8',
      },
    ),
  );

  static const _ttl = Duration(minutes: 10);
  static final _cache = <String, (DateTime, Future<Map<String, dynamic>>)>{};

  /// Forget cached responses (pull-to-refresh).
  static void clearCache() => _cache.clear();

  /// Cached for [_ttl]; identical concurrent calls share one request.
  Future<Map<String, dynamic>> get(String endpoint, {Map<String, dynamic>? params}) {
    final key = '$endpoint|$params';
    final hit = _cache[key];
    if (hit != null && DateTime.now().difference(hit.$1) < _ttl) return hit.$2;

    // shortcut: whole cache dropped past 300 entries (search queries add up), upgrade to LRU if it ever matters.
    if (_cache.length > 300) _cache.clear();
    final future = _fetch(endpoint, params);
    _cache[key] = (DateTime.now(), future);
    // Failures must not stay cached.
    future.catchError((_) {
      if (identical(_cache[key]?.$2, future)) _cache.remove(key);
      return const <String, dynamic>{};
    });
    return future;
  }

  Future<Map<String, dynamic>> _fetch(String endpoint, Map<String, dynamic>? params) async {
    try {
      final response = await _dio.get(endpoint, queryParameters: params);

      if (response.statusCode == 200 && response.data is Map) {
        return (response.data as Map).cast<String, dynamic>();
      } else if (response.statusCode == 200) {
        return {};
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Server Error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Network timeout. Please check your connection.');
      } else if (e.type == DioExceptionType.badResponse) {
        throw Exception('Server error: ${e.response?.statusCode}');
      }
      throw Exception('Unexpected network error: ${e.message}');
    } catch (e) {
      throw Exception('Request failed: $e');
    }
  }
}
