/// API endpoints - mirrors ApiList.java from Android app
class ApiList {
  static const String base =
      "https://smartinventory.desss-portfolio.com/smart_inventory_api.php?action=";

  // Auth
  static const String signup = "${base}signup";
  static const String login = "${base}login";
  static const String verification = "${base}verify";
  static const String changePassword = "${base}changepwd";
  static const String signup2 = "${base}signuptwo";
  static const String forgetPassword = "${base}forgot_signup&phone_number=";

  // Rooms
  static const String addRoom = "${base}addroom";
  static const String rooms = "${base}getdataroom&user_id=";
  static const String getRooms = "${base}getrooms";
  static const String updateRooms = "${base}addrooms";

  // Boxes
  static const String addBox = "${base}addbox";
  static const String boxes = "${base}getdatabox&room_id=";

  // General Items
  static const String addItem = "${base}additem";
  static const String updateItem = "${base}updateitem";
  static const String items = "${base}getdataitem&box_id=";
  static const String deleteItem = "${base}deleteitem";
  static const String viewItem = "${base}detailitem&item_id=";
  static const String quikAdd = "${base}quickadd";
  static const String quikAddDress = "${base}quickadd_dress";

  // Dress
  static const String addDress = "${base}dress_additem";
  static const String updateDress = "${base}update_dress";
  static const String detailDress = "${base}detail_dress";

  // Fridge (old)
  static const String fridgeList = "${base}fridge_list";
  static const String updateFridge = "${base}update_fridge";
  static const String addFridge = "${base}addfridge";
  static const String fridgeDetails = "${base}detail_fridge";
  static const String addFridgeItem = "${base}fridge_additem";

  // Fridge (new)
  static const String newFridgeRoom = "${base}check_is_rooms&user_id=";
  static const String newFridgeItem = "${base}room_item_list&user_id=";
  static const String newFridgeExpiryItem = "${base}overall_item_list&user_id=";
  static const String newFridgeAddItem = "${base}custom_fridgee_insert";
  static const String newFridgeUpdateItem = "${base}test_custom_fridgee_update";
  static const String newFridgeDetailItem = "${base}fridge_detail";
  static const String newFridgeDeleteItem = "${base}delete_fridge_item";

  // Profile
  static const String profile = "${base}updateprofile";
  static const String viewProfile = "${base}profileview";
  static const String deleteAccount = "${base}delete_profile";

  // Static
  static const String aboutUs = "${base}aboutus_smart";
  static const String helpList = "${base}help_smart";
  static const String contactUs = "${base}contact_smart";

  // Search
  static const String wholeSearch = "${base}mobsearch";
}
