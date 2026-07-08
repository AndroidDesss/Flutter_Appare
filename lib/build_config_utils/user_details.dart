/// Static user session store - mirrors Userdetails.java
class UserDetails {
  static String userId = "";
  static String mailId = "";
  static String username = "";
  static String loginType = "";
  static String userProfilePic = "";
  static String houseName = "";
  static String boxId = "";
  static String itemId = "";
  static String boxName = "";
  static String roomName = "";
  static String roomId = "";
  static String categories = "";
  static String userPhoneNumber = "";
  static String region = "91";
  // OTP returned by /api/otp, used for the local pre-check before verify.
  static String otp = "";
  static String fridgeId = "";
  // Help value
  static String value = "0";
  // Alarm
  static String fridgeName = "";
  static int notificationId = 0;

  static void clear() {
    userId = "";
    mailId = "";
    username = "";
    loginType = "";
    userProfilePic = "";
    houseName = "";
    boxId = "";
    itemId = "";
    boxName = "";
    roomName = "";
    roomId = "";
    categories = "";
    userPhoneNumber = "";
    fridgeId = "";
  }
}
