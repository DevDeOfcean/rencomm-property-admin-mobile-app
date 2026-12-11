import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';
import '../../core/models/repair_model.dart';
import '../../core/network/api_client.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class RepairRepository {
  final ApiClient _apiClient;

  RepairRepository(this._apiClient);

  MediaType _mediaTypeForPath(String path) {
    final extension = path.split('.').last.toLowerCase();
    if (extension == 'svg') return MediaType('image', 'svg+xml');
    if (const {
      '3gp',
      'avi',
      'm4v',
      'mkv',
      'mov',
      'mp4',
      'mpeg',
      'mpg',
      'webm',
    }.contains(extension)) {
      final subtype = switch (extension) {
        '3gp' => '3gpp',
        'm4v' => 'x-m4v',
        'mkv' => 'x-matroska',
        'mov' => 'quicktime',
        _ => extension,
      };
      return MediaType('video', subtype);
    }
    return MediaType(
      'image',
      ['jpg', 'jpeg'].contains(extension) ? 'jpeg' : extension,
    );
  }

  Future<List<RepairModel>> getRepairs({String? status}) async {
    try {
      final response = await _apiClient.dio.get(
        ApiConstants.repairs,
        queryParameters: status != null ? {'status': status} : null,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List<dynamic> data = response.data['repairs'];
        return data.map((json) => RepairModel.fromJson(json)).toList();
      } else {
        throw ServerFailure(response.data['message'] ?? 'Failed to fetch repairs');
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map ? e.response?.data['message'] : null;
      throw ServerFailure(message ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> updateRepairStatus(String id, String status) async {
    try {
      final response = await _apiClient.dio.put(
        '${ApiConstants.repairs}/$id/status',
        data: {'status': status},
      );

      if (response.statusCode != 200 || response.data['success'] != true) {
        throw ServerFailure(response.data['message'] ?? 'Failed to update status');
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map ? e.response?.data['message'] : null;
      throw ServerFailure(message ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<RepairModel> createRepairRequest(Map<String, dynamic> data) async {
    try {
      final requestData = Map<String, dynamic>.from(data)..remove('images');
      final selectedMedia = data['images'];
      dynamic payload = requestData;
      if (selectedMedia is List && selectedMedia.isNotEmpty) {
        final files = selectedMedia.whereType<XFile>().toList();
        final existingImages = selectedMedia.whereType<String>().toList();
        if (files.length + existingImages.length != selectedMedia.length) {
          throw ArgumentError('Repair media must be files or image URLs.');
        }
        if (files.isEmpty) {
          requestData['images'] = existingImages;
        } else {
          final formData = FormData.fromMap(requestData);
          if (existingImages.isNotEmpty) {
            formData.fields.add(
              MapEntry('images', jsonEncode(existingImages)),
            );
          }
          for (final media in files) {
          formData.files.add(MapEntry(
            'images',
            await MultipartFile.fromFile(
              media.path,
              filename: media.name,
              contentType: _mediaTypeForPath(media.path),
            ),
          ));
          }
          payload = formData;
        }
      }

      final response = await _apiClient.dio.post(
        ApiConstants.repairs,
        data: payload,
      );

      if (response.statusCode == 201 && response.data['success'] == true) {
        return RepairModel.fromJson(response.data['repairRequest']);
      } else {
        throw ServerFailure(response.data['message'] ?? 'Failed to create repair request');
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map ? e.response?.data['message'] : null;
      throw ServerFailure(message ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> assignStaff(String id, String staffId) async {
    try {
      final response = await _apiClient.dio.put(
        '${ApiConstants.repairs}/$id/assign',
        data: {'staffId': staffId},
      );

      if (response.statusCode != 200 || response.data['success'] != true) {
        throw ServerFailure(response.data['message'] ?? 'Failed to assign staff');
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map ? e.response?.data['message'] : null;
      throw ServerFailure(message ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> resolveRepairRequest(
    String id, {
    required String status,
    List<File>? completionMedia,
    String? completionNotes,
  }) async {
    try {
      dynamic payload = {
        'status': status,
        if (completionNotes != null) 'completionNotes': completionNotes,
      };
      if (completionMedia != null && completionMedia.isNotEmpty) {
        final formData = FormData.fromMap(payload);
        for (final media in completionMedia) {
          formData.files.add(MapEntry(
            'completionImages',
            await MultipartFile.fromFile(
              media.path,
              filename: media.uri.pathSegments.last,
              contentType: _mediaTypeForPath(media.path),
            ),
          ));
        }
        payload = formData;
      }

      final response = await _apiClient.dio.put(
        '${ApiConstants.repairs}/$id/status',
        data: payload,
      );

      if (response.statusCode != 200 || response.data['success'] != true) {
        throw ServerFailure(response.data['message'] ?? 'Failed to resolve request');
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map ? e.response?.data['message'] : null;
      throw ServerFailure(message ?? 'Network error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
