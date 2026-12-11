import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';
import '../../core/models/property_model.dart';
import '../../core/models/paginated_response.dart';
import '../../core/network/api_client.dart';

class PropertyRepository {
  final ApiClient _apiClient;

  PropertyRepository(this._apiClient);

  Future<PaginatedResponse<PropertyModel>> getProperties({
    int page = 1,
    int limit = 10,
    String? search,
    String? createdById,
    bool? vacantOnly,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'limit': limit,
        if (search != null) 'search': search,
        if (createdById != null) 'createdById': createdById,
        if (vacantOnly == true) 'vacant': 'true',
      };

      final response = await _apiClient.dio.get(
        ApiConstants.properties,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return PaginatedResponse<PropertyModel>.fromJson(
          response.data,
          (json) => PropertyModel.fromJson(json),
          dataKey: 'properties',
        );
      } else {
        throw ServerFailure(
            response.data['message'] ?? 'Failed to fetch properties');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<PropertyModel> getPropertyById(String id) async {
    try {
      final response =
          await _apiClient.dio.get('${ApiConstants.properties}/$id');

      if (response.statusCode == 200 && response.data['success'] == true) {
        return PropertyModel.fromJson(response.data['property']);
      } else {
        throw ServerFailure(
            response.data['message'] ?? 'Failed to fetch property');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<FormData> _toPropertyFormData(
      Map<String, dynamic> propertyData) async {
    final formDataMap = <String, dynamic>{};
    propertyData.forEach((key, value) {
      if (key == 'images' || key == 'existingMedia') return;
      formDataMap[key] =
          value is List || value is Map ? jsonEncode(value) : value;
    });

    final existingMedia = propertyData['existingMedia'];
    if (existingMedia is List) {
      formDataMap['existingMedia'] = jsonEncode(existingMedia);
    } else {
      final currentImages = propertyData['images'];
      if (currentImages is List &&
          currentImages.every((item) => item is String)) {
        formDataMap['existingMedia'] = jsonEncode(currentImages);
      }
    }

    final formData = FormData.fromMap(formDataMap);
    final mediaFiles = propertyData['images'];
    if (mediaFiles is List) {
      for (final media in mediaFiles) {
        if (media is String) continue;
        if (media is! XFile) throw ArgumentError('Property media is invalid.');
        formData.files.add(MapEntry(
          'images',
          await MultipartFile.fromFile(media.path, filename: media.name),
        ));
      }
    }
    return formData;
  }

  Future<PropertyModel> createProperty(
      Map<String, dynamic> propertyData) async {
    try {
      final mediaFiles = propertyData['images'];
      final hasMediaFiles =
          mediaFiles is List && mediaFiles.any((media) => media is XFile);
      dynamic dataPayload;
      if (hasMediaFiles) {
        dataPayload = await _toPropertyFormData(propertyData);
      } else {
        dataPayload = Map<String, dynamic>.from(propertyData)
          ..remove('images')
          ..remove('existingMedia');
      }

      final response = await _apiClient.dio.post(
        ApiConstants.properties,
        data: dataPayload,
      );

      if (response.statusCode == 201 && response.data['success'] == true) {
        return PropertyModel.fromJson(response.data['property']);
      } else {
        throw ServerFailure(
            response.data['message'] ?? 'Failed to create property');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<PropertyModel> updateProperty(
      String id, Map<String, dynamic> propertyData) async {
    try {
      final mediaFiles = propertyData['images'];
      final hasNewMedia =
          mediaFiles is List && mediaFiles.any((media) => media is XFile);
      dynamic dataPayload;
      if (hasNewMedia) {
        dataPayload = await _toPropertyFormData(propertyData);
      } else {
        final jsonPayload = Map<String, dynamic>.from(propertyData);
        final currentImages = jsonPayload.remove('images');
        if (!jsonPayload.containsKey('existingMedia') &&
            currentImages is List &&
            currentImages.every((item) => item is String)) {
          jsonPayload['existingMedia'] = currentImages;
        }
        dataPayload = jsonPayload;
      }

      final response = await _apiClient.dio.put(
        '${ApiConstants.properties}/$id',
        data: dataPayload,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return PropertyModel.fromJson(response.data['property']);
      } else {
        throw ServerFailure(
            response.data['message'] ?? 'Failed to update property');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> deleteProperty(String id) async {
    try {
      final response =
          await _apiClient.dio.delete('${ApiConstants.properties}/$id');

      if (response.statusCode != 200 || response.data['success'] != true) {
        throw ServerFailure(
            response.data['message'] ?? 'Failed to delete property');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> updateRoom(String roomId, Map<String, dynamic> roomData) async {
    try {
      final response = await _apiClient.dio.put(
        '${ApiConstants.properties}/rooms/$roomId',
        data: roomData,
      );

      if (response.statusCode != 200 || response.data['success'] != true) {
        throw ServerFailure(
            response.data['message'] ?? 'Failed to update room');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> addFloor(String propertyId, String floorNumber) async {
    try {
      final response = await _apiClient.dio.post(
        '${ApiConstants.properties}/$propertyId/floors',
        data: {'number': floorNumber},
      );

      if ((response.statusCode != 201 && response.statusCode != 200) ||
          response.data['success'] != true) {
        throw ServerFailure(response.data['message'] ?? 'Failed to add floor');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> updateFloor(String floorId, String floorNumber) async {
    try {
      final response = await _apiClient.dio.put(
        '${ApiConstants.properties}/floors/$floorId',
        data: {'number': floorNumber},
      );

      if (response.statusCode != 200 || response.data['success'] != true) {
        throw ServerFailure(
            response.data['message'] ?? 'Failed to update floor');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> deleteFloor(String floorId) async {
    try {
      final response = await _apiClient.dio.delete(
        '${ApiConstants.properties}/floors/$floorId',
      );

      if (response.statusCode != 200 || response.data['success'] != true) {
        throw ServerFailure(
            response.data['message'] ?? 'Failed to delete floor');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> addRoom(String propertyId, Map<String, dynamic> roomData) async {
    try {
      final response = await _apiClient.dio.post(
        '${ApiConstants.properties}/$propertyId/rooms',
        data: roomData,
      );

      if ((response.statusCode != 201 && response.statusCode != 200) ||
          response.data['success'] != true) {
        throw ServerFailure(response.data['message'] ?? 'Failed to add room');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> deleteRoom(String roomId) async {
    try {
      final response = await _apiClient.dio.delete(
        '${ApiConstants.properties}/rooms/$roomId',
      );

      if (response.statusCode != 200 || response.data['success'] != true) {
        throw ServerFailure(
            response.data['message'] ?? 'Failed to delete room');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
