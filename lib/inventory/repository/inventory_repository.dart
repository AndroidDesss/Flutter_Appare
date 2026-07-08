import 'dart:io';
import 'package:appare/build_config_utils/api_list.dart';
import 'package:appare/inventory/entity/inventory_entity.dart';
import 'package:appare/network_utils/generic_repository.dart';

/// Data source for rooms, boxes, general items and dress items.
class InventoryRepository {
  final GenericRepository _genericRepository = GenericRepository();

  // ----- ROOMS -----
  Future<List<RoomEntity>> getRooms(String userId, String categories) async {
    final response = await _genericRepository.getData(
      "${ApiList.rooms}$userId&keyword=$categories",
      fromJson: (json) => RoomEntity.fromJson(json),
    );
    return response.data;
  }

  Future<bool> addRoom(String userId, String name, String categories) async {
    final response = await _genericRepository.postForm(
      ApiList.addRoom,
      {'user_id': userId, 'room_name': name, 'keyword': categories},
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull != null;
  }

  Future<List<RoomEntity>> getAvailableRooms(
      String userId, String categories) async {
    final response = await _genericRepository.getData(
      "${ApiList.getRooms}&keyword=$categories&user_id=$userId",
      fromJson: (json) => RoomEntity.fromJson(json),
    );
    return response.data;
  }

  Future<bool> updateRoomChoices(
      String userId, String categories, List<String> names) async {
    final arr = names.join(",");
    final url =
        "${ApiList.updateRooms}&user_id=$userId&keyword=$categories&room_name=$arr";
    final response = await _genericRepository.postForm(
      url,
      {},
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull != null;
  }

  // ----- BOXES -----
  Future<List<BoxEntity>> getBoxes(String roomId) async {
    final response = await _genericRepository.getData(
      "${ApiList.boxes}$roomId",
      fromJson: (json) => BoxEntity.fromJson(json),
    );
    return response.data;
  }

  Future<bool> addBox(
      String userId, String roomId, String name, String categories) async {
    final response = await _genericRepository.postForm(
      ApiList.addBox,
      {
        'user_id': userId,
        'room_id': roomId,
        'box_name': name,
        'keyword': categories,
      },
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull != null;
  }

  // ----- ITEMS -----
  Future<List<ItemEntity>> getItems(String boxId) async {
    final response = await _genericRepository.getData(
      "${ApiList.items}$boxId",
      fromJson: (json) => ItemEntity.fromJson(json),
    );
    return response.data;
  }

  Future<Map<String, dynamic>?> addItem(
      Map<String, String> fields, File imageFile) async {
    final response = await _genericRepository.postMultipart(
      ApiList.addItem,
      fields,
      imageFile: imageFile,
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull;
  }

  Future<bool> addDressItem(
      Map<String, String> fields, File imageFile) async {
    final response = await _genericRepository.postMultipart(
      ApiList.addDress,
      fields,
      imageFile: imageFile,
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull != null;
  }

  Future<Map<String, dynamic>?> viewItem(String itemId) async {
    final response = await _genericRepository.getData(
      "${ApiList.viewItem}$itemId",
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull;
  }

  Future<bool> updateItem(
      Map<String, String> fields, File? imageFile) async {
    final response = await _genericRepository.postMultipart(
      ApiList.updateItem,
      fields,
      imageFile: imageFile,
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull != null;
  }

  Future<bool> deleteItem(String userId, String itemId) async {
    final response = await _genericRepository.postForm(
      ApiList.deleteItem,
      {'user_id': userId, 'item_id': itemId},
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull != null;
  }

  Future<bool> quickAdd(
      bool isDress, Map<String, String> fields, File imageFile) async {
    final url = isDress ? ApiList.quikAddDress : ApiList.quikAdd;
    final response = await _genericRepository.postMultipart(
      url,
      fields,
      imageFile: imageFile,
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull != null;
  }

  // ----- DRESS DETAIL -----
  Future<Map<String, dynamic>?> viewDressItem(
      String itemId, String userId) async {
    final response = await _genericRepository.postForm(
      ApiList.detailDress,
      {'item_id': itemId, 'user_id': userId},
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull;
  }

  Future<bool> updateDressItem(
      Map<String, String> fields, File? imageFile) async {
    final response = await _genericRepository.postMultipart(
      ApiList.updateDress,
      fields,
      imageFile: imageFile,
      fromJson: GenericRepository.asMap,
    );
    return response.firstOrNull != null;
  }
}
