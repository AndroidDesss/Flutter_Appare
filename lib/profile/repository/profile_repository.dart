import 'dart:io';
import 'package:appare/build_config_utils/api_list.dart';
import 'package:appare/network_utils/generic_repository.dart';

/// Data source for viewing and updating the user's profile.
class ProfileRepository {
  final GenericRepository _genericRepository = GenericRepository();

  Future<Map<String, dynamic>?> viewProfile(String userId) async {
    final response = await _genericRepository.postForm(
      ApiList.viewProfile,
      {'user_id': userId},
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull;
  }

  /// PUT /api/updateprofile
  /// (form-data: user_id, username, email_id, address, country, profile[file]).
  Future<bool> updateProfile(
      Map<String, String> fields, File? imageFile) async {
    final response = await _genericRepository.postMultipart(
      ApiList.profile,
      fields,
      imageFile: imageFile,
      imageFieldName: 'profile',
      method: 'PUT',
      fromJson: GenericRepository.asMap,
    );
    return response.raw['code'] == 1;
  }
}
