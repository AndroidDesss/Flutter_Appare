/// Help/FAQ item
class HelpEntity {
  final String question;
  final String answer;

  HelpEntity({required this.question, required this.answer});

  factory HelpEntity.fromJson(Map<String, dynamic> json) => HelpEntity(
        question: (json['help_qus'] ?? json['question'] ?? "").toString(),
        answer: (json['help_ans'] ?? json['answer'] ?? "").toString(),
      );
}

/// Whole search result
class SearchEntity {
  final String itemId;
  final String itemName;
  final String itemImage;
  final String keyword;

  SearchEntity({
    required this.itemId,
    required this.itemName,
    this.itemImage = "",
    this.keyword = "",
  });

  factory SearchEntity.fromJson(Map<String, dynamic> json) => SearchEntity(
        itemId: (json['item_id'] ?? "").toString(),
        itemName: (json['item_name'] ?? "").toString(),
        itemImage: (json['item_image'] ?? json['image'] ?? "").toString(),
        keyword: (json['keyword'] ?? "").toString(),
      );
}
