import 'package:appare/build_config_utils/api_list.dart';
import 'package:appare/build_config_utils/shared_pref.dart';
import 'package:appare/network_utils/common_api_response.dart';
import 'package:appare/network_utils/generic_repository.dart';

/// Data source for authentication & session persistence. Network calls go
/// through [GenericRepository]; local session/credentials use [SharedPrefsHelper].
class AuthRepository {
  final GenericRepository _genericRepository = GenericRepository();

  // ----- Remote (network) -----
  Future<CommonApiResponse<Map<String, dynamic>>> login(
      Map<String, String> fields) {
    return _genericRepository.postForm(
      ApiList.login,
      fields,
      fromJson: GenericRepository.asMap,
    );
  }

  Future<CommonApiResponse<Map<String, dynamic>>> signup(
      Map<String, String> fields) {
    return _genericRepository.postForm(
      ApiList.signup,
      fields,
      fromJson: GenericRepository.asMap,
    );
  }

  /// PUT /api/verify (form-data: user_id). The OTP itself is checked locally
  /// before this call, so only the user id is sent.
  Future<CommonApiResponse<Map<String, dynamic>>> verify(String userId) {
    return _genericRepository.postMultipart(
      ApiList.verification,
      {'user_id': userId},
      method: 'PUT',
      fromJson: GenericRepository.asMap,
    );
  }

  /// PUT /api/signuptwo (form-data: house_name, address, city, state, user_id)
  Future<CommonApiResponse<Map<String, dynamic>>> signup2(
      Map<String, String> fields) {
    return _genericRepository.postMultipart(
      ApiList.signup2,
      fields,
      method: 'PUT',
      fromJson: GenericRepository.asMap,
    );
  }

  /// Sends an OTP to [phone] for the given dial-code [region].
  /// Signup flow uses /api/open_otp; forgot-password flow uses /api/otp.
  /// POST (form-data: phone, region) -> { data: [{ otp, user_id }] }
  Future<CommonApiResponse<Map<String, dynamic>>> sendOtp(
      String phone, String region,
      {required bool isSignup}) {
    return _genericRepository.postMultipart(
      isSignup ? ApiList.openOtp : ApiList.otp,
      {'phone': phone, 'region': region},
      fromJson: GenericRepository.asMap,
    );
  }

  /// PUT /api/changepwd (form-data: user_id, password)
  Future<CommonApiResponse<Map<String, dynamic>>> changePassword(
      String userId, String newPassword) {
    return _genericRepository.postMultipart(
      ApiList.changePassword,
      {'user_id': userId, 'password': newPassword},
      method: 'PUT',
      fromJson: GenericRepository.asMap,
    );
  }

  Future<bool> deleteAccount(String userId) async {
    final response = await _genericRepository.postForm(
      ApiList.deleteAccount,
      {'user_id': userId},
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull != null;
  }

  // ----- Local (SharedPreferences) -----
  Future<void> saveCredentials(
    String phone,
    String password,
    bool remember,
  ) async {
    if (remember) {
      await SharedPrefsHelper.setString('number', phone);
      await SharedPrefsHelper.setString('password', password);
      await SharedPrefsHelper.setBool('saveLogin', true);
    } else {
      await SharedPrefsHelper.remove('number');
      await SharedPrefsHelper.remove('password');
      await SharedPrefsHelper.setBool('saveLogin', false);
    }
  }

  Future<Map<String, String>> loadSavedCredentials() async {
    final saved = SharedPrefsHelper.getBool('saveLogin') ?? false;
    if (!saved) return {};
    return {
      'number': SharedPrefsHelper.getString('number') ?? '',
      'password': SharedPrefsHelper.getString('password') ?? '',
    };
  }

  Future<void> saveSession(Map<String, String> session) async {
    await SharedPrefsHelper.setString('user_id', session['user_id'] ?? '');
    await SharedPrefsHelper.setString('mail_id', session['mail_id'] ?? '');
    await SharedPrefsHelper.setString(
        'house_name', session['house_name'] ?? '');
    await SharedPrefsHelper.setString(
        'login_type', session['login_type'] ?? '');
    await SharedPrefsHelper.setString('username', session['username'] ?? '');
    await SharedPrefsHelper.setString(
        'user_profile_pic', session['user_profile_pic'] ?? '');
    await SharedPrefsHelper.setBool('logged_in', true);
  }

  /// Returns the persisted session, or null if the user is not logged in.
  Future<Map<String, String>?> readSession() async {
    final logged = SharedPrefsHelper.getBool('logged_in') ?? false;
    if (!logged) return null;
    return {
      'user_id': SharedPrefsHelper.getString('user_id') ?? '',
      'mail_id': SharedPrefsHelper.getString('mail_id') ?? '',
      'house_name': SharedPrefsHelper.getString('house_name') ?? '',
      'login_type': SharedPrefsHelper.getString('login_type') ?? '',
      'username': SharedPrefsHelper.getString('username') ?? '',
      'user_profile_pic':
          SharedPrefsHelper.getString('user_profile_pic') ?? '',
    };
  }

  Future<void> clearSession() async {
    await SharedPrefsHelper.remove('logged_in');
    await SharedPrefsHelper.remove('user_id');
    await SharedPrefsHelper.remove('mail_id');
    await SharedPrefsHelper.remove('house_name');
    await SharedPrefsHelper.remove('login_type');
    await SharedPrefsHelper.remove('username');
    await SharedPrefsHelper.remove('user_profile_pic');
  }
}
