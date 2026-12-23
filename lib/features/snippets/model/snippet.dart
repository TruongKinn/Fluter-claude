class Snippet {
  const Snippet({
    required this.id,
    required this.title,
    required this.code,
    required this.tags,
  });

  final String id;
  final String title;
  final String code;
  final String tags;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        [title, code, tags].any((v) => v.toLowerCase().contains(q));
  }

  factory Snippet.fromJson(Map<String, dynamic> json) => Snippet(
        id: json['id'] as String,
        title: json['title'] as String,
        code: json['code'] as String,
        tags: json['tags'] as String? ?? '',
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'code': code, 'tags': tags};
}
