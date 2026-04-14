class FavoriteItem {
  final String id;
  final String type;
  final String index;
  final String name;

  FavoriteItem({
    required this.id,
    required this.type,
    required this.index,
    required this.name,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'index': index,
    'name': name,
  };

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    return FavoriteItem(
      id: json['id'],
      type: json['type'],
      index: json['index'],
      name: json['name'],
    );
  }
}
