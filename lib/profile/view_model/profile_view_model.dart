import 'dart:io';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/profile/repository/profile_repository.dart';
import 'package:appare/network_utils/generic_view_model.dart';

/// View-model for the profile screen. Delegates data access to
/// [ProfileRepository]; the view owns its form/edit UI state.
class ProfileViewModel extends GenericViewModel {
  final ProfileRepository _repo;
  ProfileViewModel({ProfileRepository? repository})
      : _repo = repository ?? ProfileRepository();

  Future<Map<String, dynamic>?> viewProfile() {
    return _repo.viewProfile(UserDetails.userId);
  }

  Future<bool> updateProfile({
    required String username,
    required String address,
    required String email,
    required String country,
    File? imageFile,
  }) {
    return _repo.updateProfile(
      {
        'user_id': UserDetails.userId,
        'username': username,
        'email_id': email,
        'address': address,
        'country': country,
      },
      imageFile,
    );
  }
}
