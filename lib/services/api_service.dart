import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import '../models/event_model.dart';

class ApiService {
  static const String baseUrl = 'http://103.160.63.165/api';
  late Dio _dio;
  final GetStorage _storage = GetStorage();

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptor for authentication
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = _storage.read('auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expired, clear storage
          _storage.remove('auth_token');
          _storage.remove('user_data');
        }
        handler.next(error);
      },
    ));
  }

  // Authentication Methods
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String studentNumber,
    required String major,
    required int classYear,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _dio.post('/register', data: {
        'name': name,
        'email': email,
        'student_number': studentNumber,
        'major': major,
        'class_year': classYear,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> login({
    required String studentNumber,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/login', data: {
        'student_number': studentNumber,
        'password': password,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/logout');
    } catch (e) {
      // Continue with logout even if API call fails
    } finally {
      _storage.remove('auth_token');
      _storage.remove('user_data');
    }
  }

  // Event Methods
  Future<List<Event>> getEvents({
    String? search,
    String? category,
    String? date,
    int? limit,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null) queryParams['search'] = search;
      if (category != null) queryParams['category'] = category;
      if (date != null) queryParams['date'] = date;
      if (limit != null) queryParams['limit'] = limit;

      final response = await _dio.get('/events', queryParameters: queryParams);

      if (response.data['success'] == true) {
        dynamic eventsData = response.data['data'];
        log("Data type: ${eventsData.runtimeType}, Data: $eventsData");

        List<dynamic> eventsList = [];

        if (eventsData is List) {
          // Jika data langsung berupa List
          eventsList = eventsData;
        } else if (eventsData is Map<String, dynamic>) {
          // Jika data adalah Map, periksa apakah ada kunci 'events'
          if (eventsData.containsKey('events')) {
            // Format baru: data.events berisi array event
            eventsList = eventsData['events'] as List<dynamic>;
          } else {
            // Format lama: seluruh Map adalah data event
            eventsList = eventsData.values.toList();
          }
        } else {
          // Jika data kosong atau null
          eventsList = [];
        }

        log("Events list: $eventsList");
        return eventsList.map((json) => Event.fromJson(json)).toList();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch events');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Event> getEvent(int id) async {
    try {
      final response = await _dio.get('/events/$id');

      if (response.data['success'] == true) {
        return Event.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch event');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> createEvent({
    required String name,
    required String description,
    required String category,
    required String startDate,
    required String endDate,
    required String time,
    required String location,
    required int maxParticipants,
  }) async {
    try {
      Map<String, dynamic> data = {
        'name': name,
        'description': description,
        'date': startDate,
        "start_date": startDate,
        "end_date": endDate,
        "title": name,
        "price": 0,
        'time': time,
        'location': location,
        'max_attendees': maxParticipants,
        'category': category,
        'image_url': "",
      };

      log(jsonEncode(data));

      final response = await _dio.post('/events', data: data);

      return response.data;
    } on DioException catch (e, s) {
      log("Error Create : $e/nStacktrace : $s");
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> registerForEvent(int eventId) async {
    try {
      final response = await _dio.post('/events/$eventId/register');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> unregisterFromEvent(int eventId) async {
    try {
      final response = await _dio.delete('/events/$eventId/unregister');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Error handling
  String _handleError(DioException error) {
    if (error.response != null) {
      final data = error.response!.data;
      if (data is Map<String, dynamic>) {
        if (data.containsKey('message')) {
          return data['message'];
        }
        if (data.containsKey('errors')) {
          final errors = data['errors'] as Map<String, dynamic>;
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            return firstError.first.toString();
          }
        }
      }
      return 'Server error: ${error.response!.statusCode}';
    } else if (error.type == DioExceptionType.connectionTimeout) {
      return 'Connection timeout. Please check your internet connection.';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      return 'Request timeout. Please try again.';
    } else if (error.type == DioExceptionType.connectionError) {
      return 'No internet connection. Please check your network.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}
