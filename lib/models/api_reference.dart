class ApiReference {
  final String index;
  final String name;
  final String url;

  ApiReference({required this.index, required this.name, required this.url});

  factory ApiReference.fromJson(Map<String, dynamic> json) {
    return ApiReference(
      index: json['index'] ?? '',
      name: json['name'] ?? '',
      url: json['url'] ?? '',
    );
  }
}
