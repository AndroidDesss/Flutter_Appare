import 'dart:io';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/inventory/entity/inventory_entity.dart';
import 'package:appare/inventory/repository/inventory_repository.dart';
import 'package:appare/network_utils/generic_view_model.dart';

/// View-model for rooms, boxes and (general/dress) items. Holds the loaded
/// lists and loading state; delegates data access to [InventoryRepository].
class InventoryViewModel extends GenericViewModel {
  final InventoryRepository _repo;
  InventoryViewModel({InventoryRepository? repository})
      : _repo = repository ?? InventoryRepository();

  List<RoomEntity> _rooms = [];
  List<BoxEntity> _boxes = [];
  List<ItemEntity> _items = [];
  List<RoomEntity> _availableRooms = [];

  List<RoomEntity> get rooms => _rooms;
  List<BoxEntity> get boxes => _boxes;
  List<ItemEntity> get items => _items;
  List<RoomEntity> get availableRooms => _availableRooms;

  // ----- ROOMS -----
  Future<void> loadRooms() async {
    _rooms = [];
    setLoading(true);
    _rooms = await _repo.getRooms(UserDetails.userId, UserDetails.categories);
    setLoading(false);
  }

  Future<bool> addRoom(String name) async {
    final ok =
        await _repo.addRoom(UserDetails.userId, name, UserDetails.categories);
    if (ok) {
      await loadRooms();
      return true;
    }
    return false;
  }

  Future<void> loadAvailableRooms() async {
    _availableRooms = [];
    setLoading(true);
    _availableRooms = await _repo.getAvailableRooms(
        UserDetails.userId, UserDetails.categories);
    setLoading(false);
  }

  Future<bool> updateRoomChoices(List<String> names) {
    return _repo.updateRoomChoices(
        UserDetails.userId, UserDetails.categories, names);
  }

  // ----- BOXES -----
  Future<void> loadBoxes(String roomId) async {
    _boxes = [];
    setLoading(true);
    _boxes = await _repo.getBoxes(
        roomId, UserDetails.userId, UserDetails.categories);
    setLoading(false);
  }

  Future<bool> addBox(String name) async {
    final ok = await _repo.addBox(
        UserDetails.userId, UserDetails.roomId, name, UserDetails.categories);
    if (ok) {
      await loadBoxes(UserDetails.roomId);
      return true;
    }
    return false;
  }

  // ----- ITEMS -----
  Future<void> loadItems(String boxId) async {
    _items = [];
    setLoading(true);
    _items =
        await _repo.getItems(boxId, UserDetails.userId, UserDetails.categories);
    setLoading(false);
  }

  Future<bool> addItem({
    required String name,
    required String date,
    required String description,
    required String tag,
    required String count,
    required String price,
    required File imageFile,
    String keyword = "general",
  }) async {
    final first = await _repo.addItem(
      {
        'item_name': name,
        'date': date,
        'item_description': description,
        'tag': tag,
        'item_count': count,
        'item_price': price,
        'box_id': UserDetails.boxId,
        'user_id': UserDetails.userId,
        'keyword': keyword,
      },
      imageFile,
    );
    if (first == null) return false;
    final msg = (first['message'] ?? "").toString();
    return !msg.contains("Already");
  }

  Future<bool> addDressItem({
    required String name,
    required String color,
    required String price,
    required String shop,
    required String count,
    required String date,
    required String description,
    required String tag,
    required File imageFile,
  }) async {
    return _repo.addDressItem(
      {
        'item_name': name,
        'color': color,
        'price': price,
        'shop': shop,
        'item_count': count,
        'purchase_date': date,
        'item_description': description,
        'tag': tag,
        'box_id': UserDetails.boxId,
        'user_id': UserDetails.userId,
        'keyword': 'dress',
      },
      imageFile,
    );
  }

  Future<Map<String, dynamic>?> viewItem(String itemId) {
    return _repo.viewItem(itemId);
  }

  Future<bool> updateItem({
    required String name,
    required String date,
    required String description,
    required String tag,
    required String count,
    required String price,
    File? imageFile,
  }) async {
    return _repo.updateItem(
      {
        'item_name': name,
        'date': date,
        'item_description': description,
        'tag': tag,
        'item_count': count,
        'item_price': price,
        'user_id': UserDetails.userId,
        'item_id': UserDetails.itemId,
      },
      imageFile,
    );
  }

  Future<bool> deleteItem() {
    return _repo.deleteItem(UserDetails.userId, UserDetails.itemId);
  }

  /// Quick add (creates room/box/item in one shot)
  Future<bool> quickAdd({
    required String name,
    required String date,
    required String description,
    required String tag,
    required String count,
    required String roomName,
    required String boxName,
    required File imageFile,
    String keyword = "general",
  }) async {
    return _repo.quickAdd(
      keyword == "dress",
      {
        'item_name': name,
        'date': date,
        'item_description': description,
        'tag': tag,
        'item_count': count,
        'room_name': roomName,
        'box_name': boxName,
        'user_id': UserDetails.userId,
        'keyword': keyword,
      },
      imageFile,
    );
  }

  // ----- DRESS DETAIL -----
  Future<Map<String, dynamic>?> viewDressItem(String itemId) {
    return _repo.viewDressItem(itemId);
  }

  Future<bool> updateDressItem({
    required String itemId,
    required String name,
    required String color,
    required String price,
    required String shop,
    required String count,
    required String date,
    required String description,
    required String tag,
    File? imageFile,
  }) async {
    return _repo.updateDressItem(
      {
        'item_name': name,
        'color': color,
        'price': price,
        'shop': shop,
        'item_count': count,
        'purchase_date': date,
        'item_description': description,
        'tag': tag,
        'user_id': UserDetails.userId,
        'item_id': itemId,
      },
      imageFile,
    );
  }
}
