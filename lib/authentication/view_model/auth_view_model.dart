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

    final userId = (first['user_id'] ?? "").toString();
    if (userId.isEmpty) {
      // A successful login always returns a user id; its absence means the
      // credentials were rejected.
      _error = (first['message'] ?? "Invalid credentials").toString();
      return {'status': 'error'};
    }

    UserDetails.userId = userId;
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

  /// Verify OTP via phone number.
  ///
  /// First checks the entered [otp] locally against the OTP returned by
  /// /api/otp; only if it matches is the verify API called.
  Future<bool> verify(String otp) async {
    if (UserDetails.otp.isNotEmpty && otp != UserDetails.otp) {
      return false;
    }
    setLoading(true);
    final response = await _repo.verify(UserDetails.userId);
    setLoading(false);
    // Backend envelope reports success via code == 1 (or returns a data row).
    return response.raw['code'] == 1 || response.firstOrNull != null;
  }

  /// Re-sends the OTP to the phone number + region captured during the
  /// signup / forgot flow. Reuses [sendOtp] so the new OTP/user id are stored
  /// (keeping the local pre-check in sync with the latest OTP).
  Future<bool> resendOtp({required bool isSignup}) async {
    final phone = UserDetails.userPhoneNumber;
    if (phone.isEmpty) return false;
    return sendOtp(phone, UserDetails.region, isSignup: isSignup);
  }

  Future<bool> signup2({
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
    final ok = response.raw['code'] == 1;
    if (ok) {
      UserDetails.houseName = houseName;
      await saveSession();
    }
    return ok;
  }

  /// Sends an OTP and stores the returned user id + phone/region + otp.
  /// [isSignup] selects the endpoint (open_otp for signup, otp for forgot).
  /// Returns true only when the backend reports success (code == 1).
  Future<bool> sendOtp(String phone, String region,
      {required bool isSignup}) async {
    setLoading(true);
    final response = await _repo.sendOtp(phone, region, isSignup: isSignup);
    setLoading(false);
    if (response.raw['code'] != 1) return false;
    final first = response.firstOrNull;
    if (first != null) {
      UserDetails.userId = (first['user_id'] ?? UserDetails.userId).toString();
      UserDetails.userPhoneNumber = phone;
      UserDetails.region = region;
      UserDetails.otp = (first['otp'] ?? "").toString();
    }
    return true;
  }

  Future<bool> changePassword(String newPassword) async {
    setLoading(true);
    final response = await _repo.changePassword(UserDetails.userId, newPassword);
    setLoading(false);
    return response.raw['code'] == 1;
  }

  Future<bool> deleteAccount() async {
    final ok = await _repo.deleteAccount(UserDetails.userId);
    if (ok) await logout();
    return ok;
  }
}
