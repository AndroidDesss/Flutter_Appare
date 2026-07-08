/// Represents a fridge room
class FridgeRoomEntity {
  final String id;
  final String name;

  FridgeRoomEntity({required this.id, required this.name});

  factory FridgeRoomEntity.fromJson(Map<String, dynamic> json) =>
      FridgeRoomEntity(
        id: (json['room_id'] ?? json['id'] ?? "").toString(),
        name: (json['room_name'] ?? json['name'] ?? "").toString(),
      );
}

/// Represents a fridge item (with expiry)
class FridgeItemEntity {
  final String itemId;
  final String boxId;
  final String roomId;
  final String name;
  final String description;
  final String count;
  final String image;
  final String price;
  final String shop;
  final String purchaseDate;
  final String expireDate;
  final String keyword;
  final String notificationID;

  FridgeItemEntity({
    required this.itemId,
    this.boxId = "",
    this.roomId = "",
    required this.name,
    this.description = "",
    this.count = "",
    this.image = "",
    this.price = "",
    this.shop = "",
    this.purchaseDate = "",
    this.expireDate = "",
    this.keyword = "",
    this.notificationID = "",
  });

  factory FridgeItemEntity.fromJson(Map<String, dynamic> json) =>
      FridgeItemEntity(
        itemId: (json['item_id'] ?? "").toString(),
        boxId: (json['box_id'] ?? "").toString(),
        roomId: (json['room_id'] ?? "").toString(),
        name: (json['item_name'] ?? "").toString(),
        description: (json['item_description'] ?? "").toString(),
        count: (json['item_count'] ?? "").toString(),
        image: (json['image'] ?? json['item_image'] ?? "").toString(),
        price: (json['price'] ?? json['item_price'] ?? "").toString(),
        shop: (json['shop'] ?? "").toString(),
        purchaseDate: (json['purchase_date'] ?? "").toString(),
        expireDate: (json['expire_date'] ?? "").toString(),
        keyword: (json['keyword'] ?? "").toString(),
        notificationID: (json['notificationID'] ?? "").toString(),
      );
}
