// lib/services/api_service.dart

import 'dart:io';
import 'package:dio/dio.dart';
import '../models/property.dart';

class ApiService {
  static const String baseUrl = 'http://147.182.207.192:8003';
  late Dio dio;

  ApiService() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 8000),
        receiveTimeout: const Duration(seconds: 15000),
        responseType: ResponseType.json,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add request interceptor
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('[API REQUEST] ${options.method} ${options.path}');
          print('Query: ${options.queryParameters}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('[API RESPONSE] ${response.statusCode}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          print('[API ERROR] ${e.message}');
          return handler.next(e);
        },
      ),
    );
  }
  /// Get all properties with pagination and filters
  Future<Map<String, dynamic>> getProperties({
    required int page,
    required int pageSize,
    Map<String, dynamic>? filters,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'page_size': pageSize,
      };

      // Add filters if provided
      if (filters != null && filters.isNotEmpty) {
        print('Processing filters: $filters');

        filters.forEach((key, value) {
          if (value != null) {
            if (value is List) {
              print('   ✓ List parameter: $key = $value');
              queryParams[key] = value;
            } else if (value is String && value.isNotEmpty) {
              print('   ✓ String parameter: $key = $value');
              queryParams[key] = value;
            } else if (value is num && value != 0) {
              print('   ✓ Number parameter: $key = $value');
              queryParams[key] = value;
            } else {
              print('   ✗ Skipped: $key (null or empty)');
            }
          }
        });
      }

      print('Final query params: $queryParams');
      print('Fetching properties - Page: $page, Size: $pageSize');

      final response = await dio.get(
        '/properties',
        queryParameters: queryParams,
      );

      print('Response status: ${response.statusCode}');
      print('Response data type: ${response.data.runtimeType}');

      if (response.data is Map) {
        final data = response.data as Map<String, dynamic>;

        print('Response keys: ${data.keys.toList()}');

        // Extract properties list - try multiple keys
        List<dynamic> results = [];

        if (data.containsKey('results')) {
          results = data['results'] as List? ?? [];
          print('✓ Found "results" key: ${results.length} items');
        } else if (data.containsKey('properties')) {
          results = data['properties'] as List? ?? [];
          print('✓ Found "properties" key: ${results.length} items');
        } else if (data.containsKey('data')) {
          results = data['data'] as List? ?? [];
          print('✓ Found "data" key: ${results.length} items');
        } else {
          print(' No standard list key found');
        }

        // Extract total - try multiple keys
        int total = 0;
        if (data.containsKey('totalProperties')) {
          total = data['totalProperties'] as int? ?? 0;
          print('✓ Found "totalProperties": $total');
        } else if (data.containsKey('total')) {
          total = data['total'] as int? ?? 0;
          print('✓ Found "total": $total');
        } else if (data.containsKey('count')) {
          total = data['count'] as int? ?? 0;
          print('✓ Found "count": $total');
        } else if (data.containsKey('totalPages')) {
          total = data['totalPages'] as int? ?? 0;
          print(' Found "totalPages" (using as total): $total');
        } else {
          total = results.length;
          print(' No total key found, using results length: $total');
        }

        print(' Received ${results.length} properties (Total: $total)');


        return {
          'properties': results,
          'total': total,
          'page': page,
          'page_size': pageSize,
          'totalProperties': total,
        };
      } else if (response.data is List) {
        final results = response.data as List;
        print(' Response is direct List (unusual): ${results.length} items');

        return {
          'properties': results,
          'total': results.length,
          'page': page,
          'page_size': pageSize,
          'totalProperties': results.length,
        };
      }

      print(' Unexpected response format');

      return {
        'properties': [],
        'total': 0,
        'page': page,
        'page_size': pageSize,
        'totalProperties': 0,
      };
    } on DioException catch (e) {
      final errorMsg = _handleDioError(e);
      print('Dio Error in getProperties: $errorMsg');
      print('   Status code: ${e.response?.statusCode}');
      print('   Response: ${e.response?.data}');
      throw errorMsg;
    } catch (e) {
      print('Unexpected error in getProperties: $e');
      print('   Stack: ${e.toString()}');
      throw 'Unexpected error: $e';
    }
  }

  /// Get single property details
  Future<Property?> getPropertyDetail(String propertyId) async {
    try {
      print(' Fetching property detail: $propertyId');

      final response = await dio.get('/properties/$propertyId');

      if (response.data != null) {
        final property = Property.fromJson(response.data as Map<String, dynamic>);
        print(' Property loaded: ${property.title}');
        return property;
      }

      print(' No data for property: $propertyId');
      return null;
    } on DioException catch (e) {
      final errorMsg = _handleDioError(e);
      print(' Error in getPropertyDetail: $errorMsg');
      throw errorMsg;
    }
  }

  /// Upload image for a property
  Future<bool> uploadPropertyImage({
    required String propertyId,
    required String imagePath,
  }) async {
    try {
      print('Uploading image for property: $propertyId');
      print('   Image path: $imagePath');

      final formData = FormData.fromMap({
        'property_id': propertyId,
        'image': await MultipartFile.fromFile(
          imagePath,
          filename:
          'property_${propertyId}_${DateTime.now().millisecondsSinceEpoch}.jpg',
          contentType: DioMediaType('image', 'jpeg'),
        ),
      });

      print(' Sending upload request...');

      final response = await dio.post(
        '/properties/$propertyId/upload-image',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        ),
      );

      final success = response.statusCode == 200 || response.statusCode == 201;

      if (success) {
        print(' Image uploaded successfully!');
      } else {
        print(' Upload response status: ${response.statusCode}');
      }

      return success;
    } on DioException catch (e) {
      final errorMsg = _handleDioError(e);
      print(' Error uploading image: $errorMsg');
      throw errorMsg;
    }
  }

  /// Filter properties by multiple criteria
  Future<Map<String, dynamic>> filterProperties({
    required int page,
    required int pageSize,
    double? minPrice,
    double? maxPrice,
    String? location,
    List<String>? tags,
    String? status,
  }) async {
    try {
      final filters = <String, dynamic>{};

      if (minPrice != null) filters['min_price'] = minPrice.toInt();
      if (maxPrice != null) filters['max_price'] = maxPrice.toInt();
      if (location != null && location.isNotEmpty) filters['location'] = location;
      if (tags != null && tags.isNotEmpty) filters['tags'] = tags;
      if (status != null && status.isNotEmpty) filters['status'] = status;

      print('🎯 Filtering with: $filters');

      return await getProperties(
        page: page,
        pageSize: pageSize,
        filters: filters,
      );
    } catch (e) {
      print(' Error in filterProperties: $e');
      rethrow;
    }
  }

  /// Search properties by query
  Future<Map<String, dynamic>> searchProperties({required String query}) {
    return getProperties(
      page: 1,
      pageSize: 20,
      filters: {'search': query},
    );
  }

  /// Get properties by specific location
  Future<Map<String, dynamic>> getPropertiesByLocation({
    required String location,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      print(' Fetching properties in: $location');

      return await getProperties(
        page: page,
        pageSize: pageSize,
        filters: {'location': location},
      );
    } catch (e) {
      print(' Error in getPropertiesByLocation: $e');
      rethrow;
    }
  }

  /// Get properties in price range
  Future<Map<String, dynamic>> getPropertiesByPriceRange({
    required double minPrice,
    required double maxPrice,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      print('Fetching properties: \$$minPrice - \$$maxPrice');

      return await getProperties(
        page: page,
        pageSize: pageSize,
        filters: {
          'min_price': minPrice.toInt(),
          'max_price': maxPrice.toInt(),
        },
      );
    } catch (e) {
      print('Error in getPropertiesByPriceRange: $e');
      rethrow;
    }
  }

  /// Get properties with specific tags
  Future<Map<String, dynamic>> getPropertiesByTags({
    required List<String> tags,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      print(' Fetching properties with tags: $tags');

      return await getProperties(
        page: page,
        pageSize: pageSize,
        filters: {'tags': tags},
      );
    } catch (e) {
      print(' Error in getPropertiesByTags: $e');
      rethrow;
    }
  }

  /// Get properties by status
  Future<Map<String, dynamic>> getPropertiesByStatus({
    required String status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      print(' Fetching properties with status: $status');

      return await getProperties(
        page: page,
        pageSize: pageSize,
        filters: {'status': status},
      );
    } catch (e) {
      print(' Error in getPropertiesByStatus: $e');
      rethrow;
    }
  }

  /// Test API connectivity
  Future<bool> testConnection() async {
    try {
      print(' Testing API connection...');
      final response = await dio.get('/properties?page=1&page_size=1');
      print(' Connection successful!');
      return response.statusCode == 200;
    } catch (e) {
      print(' Connection failed: $e');
      return false;
    }
  }

  /// Handle Dio errors
  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout. The server took too long to respond.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout. Please try again.';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final statusMessage = e.response?.statusMessage;
        return 'Server error: $statusCode - $statusMessage';
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.unknown:
        if (e.error is SocketException) {
          return 'Network error. Please check your connection.';
        }
        return 'Network error occurred.';
      default:
        return 'An error occurred. Please try again.';
    }
  }

  /// Cleanup
  void dispose() {
    dio.close();
  }
}