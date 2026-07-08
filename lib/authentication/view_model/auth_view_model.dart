import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/authentication/repository/auth_repository.dart';
import 'package:appare/network_utils/generic_view_model.dart';

/// View-model for authentication. Holds UI state (loading/error) and session
/// business rules; delegates all data access to [AuthRepository].
class AuthViewModel extends GenericViewModel {
  final AuthRepository _repo;
  AuthViewModel({AuthRepository? repository})
      : _repo = repository ?? AuthRepository();

  String _error = "";
  String get error => _error;

  /// Save login preferences (rememberme feature)
  Future<void> saveCredentials(
    String phone,
    String password,
    bool remember,
  ) =>
      _repo.saveCredentials(phone, password, remember);

  Future<Map<String, String>> loadSavedCredentials() =>
      _repo.loadSavedCredentials();

  Future<void> saveSession() async {
    await _repo.saveSession({
      'user_id': UserDetails.userId,
      'mail_id': UserDetails.mailId,
      'house_name': UserDetails.houseName,
      'login_type': UserDetails.loginType,
      'username': UserDetails.username,
      'user_profile_pic': UserDetails.userProfilePic,
    });
  }

  Future<bool> restoreSession() async {
    final session = await _repo.readSession();
    if (session == null) return false;
    UserDetails.userId = session['user_id'] ?? '';
    UserDetails.mailId = session['mail_id'] ?? '';
    UserDetails.houseName = session['house_name'] ?? '';
    UserDetails.loginType = session['login_type'] ?? '';
    UserDetails.username = session['username'] ?? '';
    UserDetails.userProfilePic = session['user_profile_pic'] ?? '';
    return UserDetails.userId.isNotEmpty;
  }

  Future<void> logout() async {
    await _repo.clearSession();
    UserDetails.clear();
    notifyListeners();
  }

  /// login via phone+password (or gmail with email)
  /// returns: {status, housename, verify, logintype}
  Future<Map<String, String>> login({
    String email = "",
    String password = "",
    String phone = "",
    String username = "",
    String profilePic = "",
    String loginType = "normal",
  }) async {
    setLoading(true);
    _error = "";

    final response = await _repo.login({
      'email': email,
      'password': password,
      'username': username,
      'profile_pic': profilePic,
      'logintype': loginType,
      'phone_number': phone,
    });

    setLoading(false);

    final first = response.firstOrNull;
    if (first == null) {
      _error = "Login failed";
      return {'status': 'error'};
    }

    UserDetails.userId = (first['user_id'] ?? "").toString();
    UserDetails.mailId = (first['signup_user_email_id'] ?? "").toString();
    UserDetails.houseName = (first['house_name'] ?? "").toString();
    UserDetails.username = username.isEmpty
        ? (first['username'] ?? "").toString()
        : username;
    UserDetails.userProfilePic = profilePic;
    UserDetails.loginType = loginType;
    UserDetails.userPhoneNumber = phone;

    if (UserDetails.userId.isNotEmpty) {
      await saveSession();
    }

    return {
      'status': (first['message'] ?? "").toString(),
      'housename': UserDetails.houseName,
      'verify': (first['verify'] ?? "Yes").toString(),
      'logintype': (first['logintype'] ?? loginType).toString(),
    };
  }

  Future<Map<String, dynamic>> signup({
    required String username,
    required String phone,
    required String password,
  }) async {
    setLoading(true);
    final response = await _repo.signup({
      'username': username,
      'password': password,
      'phone_number': phone,
    });
    setLoading(false);
    final first = response.firstOrNull;
    if (first != null) {
      UserDetails.userId = (first['user_id'] ?? "").toString();
      UserDetails.username = username;
      UserDetails.userPhoneNumber = phone;
      UserDetails.loginType = "normal";
    }
    return first ?? {'message': 'error'};
  }

  /// Verify OTP via phone number
  Future<bool> verify(String otp) async {
    setLoading(true);
    final response = await _repo.verify(UserDetails.userId, otp);
    setLoading(false);
    final first = response.firstOrNull;
    if (first == null) return false;
    final message = (first['message'] ?? "").toString();
    return message.toLowerCase().contains("success") ||
        message.toLowerCase().contains("verify") ||
        message.toLowerCase().contains("yes");
  }

  Future<Map<String, dynamic>> signup2({
    required String houseName,
    required String address,
    required String city,
    required String state,
  }) async {
    setLoading(true);
    final response = await _repo.signup2({
      'user_id': UserDetails.userId,
      'house_name': houseName,
      'address': address,
      'city': city,
      'state': state,
    });
    setLoading(false);
    UserDetails.houseName = houseName;
    await saveSession();
    return response.firstOrNull ?? {};
  }

  Future<Map<String, dynamic>> forgotPassword(String phone) async {
    setLoading(true);
    final response = await _repo.forgotPassword(phone);
    setLoading(false);
    final first = response.firstOrNull;
    if (first != null) {
      UserDetails.userId = (first['user_id'] ?? UserDetails.userId).toString();
      UserDetails.userPhoneNumber = phone;
    }
    return first ?? {};
  }

  Future<bool> changePassword(String newPassword) async {
    setLoading(true);
    final response = await _repo.changePassword(UserDetails.userId, newPassword);
    setLoading(false);
    return response.firstOrNull != null;
  }

  Future<bool> deleteAccount() async {
    final ok = await _repo.deleteAccount(UserDetails.userId);
    if (ok) await logout();
    return ok;
  }
}
