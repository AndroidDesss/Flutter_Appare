/// Represents a Room
class RoomEntity {
  final String id;
  final String name;
  final String keyword;

  RoomEntity({required this.id, required this.name, this.keyword = ""});

  factory RoomEntity.fromJson(Map<String, dynamic> json) => RoomEntity(
        id: (json['room_id'] ?? json['id'] ?? "").toString(),
        name: (json['room_name'] ?? json['name'] ?? "").toString(),
        keyword: (json['keyword'] ?? "").toString(),
      );
}

/// Represents a Box or Closet
class BoxEntity {
  final String id;
  final String name;

  BoxEntity({required this.id, required this.name});

  factory BoxEntity.fromJson(Map<String, dynamic> json) => BoxEntity(
        id: (json['box_id'] ?? json['id'] ?? "").toString(),
        name: (json['box_name'] ?? json['name'] ?? "").toString(),
      );
}

/// Represents a general/dress item
class ItemEntity {
  final String id;
  final String name;
  final String description;
  final String count;
  final String image;
  final String price;
  final String date;
  final String tag;
  final String color;

  ItemEntity({
    required this.id,
    required this.name,
    this.description = "",
    this.count = "",
    this.image = "",
    this.price = "",
    this.date = "",
    this.tag = "",
    this.color = "",
  });

  factory ItemEntity.fromJson(Map<String, dynamic> json) => ItemEntity(
        id: (json['item_id'] ?? json['id'] ?? "").toString(),
        name: (json['item_name'] ?? json['name'] ?? "").toString(),
        description: (json['item_description'] ?? "").toString(),
        count: (json['item_count'] ?? "").toString(),
        image: (json['item_image'] ?? json['image'] ?? "").toString(),
        price: (json['item_price'] ?? "").toString(),
        date: (json['date'] ?? "").toString(),
        tag: (json['tag'] ?? "").toString(),
        color: (json['color'] ?? "").toString(),
      );
}
