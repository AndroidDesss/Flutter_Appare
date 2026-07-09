import 'dart:io';
import 'package:appare/build_config_utils/api_list.dart';
import 'package:appare/fridge/entity/fridge_entity.dart';
import 'package:appare/network_utils/generic_repository.dart';

/// Data source for the (new) fridge feature: rooms, items and expiry tracking.
class FridgeRepository {
  final GenericRepository _genericRepository = GenericRepository();

  Future<List<FridgeRoomEntity>> getRooms(String userId) async {
    final response = await _genericRepository.getData(
      "${ApiList.newFridgeRoom}$userId",
      fromJson: (json) => FridgeRoomEntity.fromJson(json),
    );
    return response.successData;
  }

  Future<List<FridgeItemEntity>> getItems(String userId, String roomId) async {
    final response = await _genericRepository.getData(
      "${ApiList.newFridgeItem}$userId&room_id=$roomId",
      fromJson: (json) => FridgeItemEntity.fromJson(json),
    );
    return response.successData;
  }

  Future<List<FridgeItemEntity>> getExpiryItems(String userId) async {
    final response = await _genericRepository.getData(
      "${ApiList.newFridgeExpiryItem}$userId",
      fromJson: (json) => FridgeItemEntity.fromJson(json),
    );
    return response.successData;
  }

  Future<bool> addItem(Map<String, String> fields, File imageFile) async {
    final response = await _genericRepository.postMultipart(
      ApiList.newFridgeAddItem,
      fields,
      imageFile: imageFile,
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull != null;
  }

  /// PUT /api/test_custom_fridgee_update (form-data)
  Future<bool> updateItem(Map<String, String> fields, File? imageFile) async {
    final response = await _genericRepository.postMultipart(
      ApiList.newFridgeUpdateItem,
      fields,
      imageFile: imageFile,
      method: 'PUT',
      fromJson: GenericRepository.asMap,
    );
    return response.isSuccess;
  }

  /// GET /api/detail_fridge?item_id=...
  Future<Map<String, dynamic>?> viewItem(String itemId) async {
    final response = await _genericRepository.getData(
      "${ApiList.fridgeDetails}?item_id=$itemId",
      fromJson: GenericRepository.asMap,
    );
    return response.isSuccess ? response.firstOrNull : null;
  }

  /// DELETE /api/deleteitem (form-data: item_id, user_id)
  Future<bool> deleteItem(String itemId, String userId) async {
    final response = await _genericRepository.postMultipart(
      ApiList.deleteItem,
      {'item_id': itemId, 'user_id': userId},
      method: 'DELETE',
      fromJson: GenericRepository.asMap,
    );
    return response.isSuccess;
  }
}
