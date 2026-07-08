import 'dart:io';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/fridge/entity/fridge_entity.dart';
import 'package:appare/fridge/repository/fridge_repository.dart';
import 'package:appare/network_utils/generic_view_model.dart';

/// View-model for the fridge feature. Holds rooms, items and expiry lists;
/// delegates data access to [FridgeRepository].
class FridgeViewModel extends GenericViewModel {
  final FridgeRepository _repo;
  FridgeViewModel({FridgeRepository? repository})
      : _repo = repository ?? FridgeRepository();

  List<FridgeRoomEntity> _rooms = [];
  List<FridgeItemEntity> _items = [];
  List<FridgeItemEntity> _expiryItems = [];

  List<FridgeRoomEntity> get rooms => _rooms;
  List<FridgeItemEntity> get items => _items;
  List<FridgeItemEntity> get expiryItems => _expiryItems;

  Future<void> loadFridgeRooms() async {
    _rooms = [];
    setLoading(true);
    _rooms = await _repo.getRooms(UserDetails.userId);
    setLoading(false);
  }

  Future<void> loadFridgeItems(String roomId) async {
    _items = [];
    setLoading(true);
    _items = await _repo.getItems(UserDetails.userId, roomId);
    setLoading(false);
  }

  Future<void> loadExpiryItems() async {
    _expiryItems = [];
    setLoading(true);
    _expiryItems = await _repo.getExpiryItems(UserDetails.userId);
    setLoading(false);
  }

  Future<bool> addFridgeItem({
    required String roomId,
    required String name,
    required String description,
    required String count,
    required String price,
    required String shop,
    required String purchaseDate,
    required String expireDate,
    required File imageFile,
    String notificationID = "0",
  }) async {
    return _repo.addItem(
      {
        'user_id': UserDetails.userId,
        'room_id': roomId,
        'item_name': name,
        'item_description': description,
        'item_count': count,
        'price': price,
        'shop': shop,
        'purchase_date': purchaseDate,
        'expire_date': expireDate,
        'keyword': 'fridge',
        'notificationID': notificationID,
      },
      imageFile,
    );
  }

  Future<bool> updateFridgeItem({
    required String itemId,
    String? roomId,
    required String name,
    required String description,
    required String count,
    required String price,
    required String shop,
    required String purchaseDate,
    required String expireDate,
    File? imageFile,
  }) async {
    return _repo.updateItem(
      {
        'user_id': UserDetails.userId,
        'item_id': itemId,
        if (roomId != null) 'room_id': roomId,
        'item_name': name,
        'item_description': description,
        'item_count': count,
        'price': price,
        'shop': shop,
        'purchase_date': purchaseDate,
        'expire_date': expireDate,
      },
      imageFile,
    );
  }

  Future<Map<String, dynamic>?> viewFridgeItem(String itemId) {
    return _repo.viewItem(itemId, UserDetails.userId);
  }

  Future<bool> deleteFridgeItem(String itemId) {
    return _repo.deleteItem(itemId, UserDetails.userId);
  }
}
