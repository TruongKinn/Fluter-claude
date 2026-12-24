class Snippet {
  const Snippet({
    required this.id,
    required this.title,
    required this.code,
    required this.tags,
    this.pinned = false,
  });

  final String id;
  final String title;
  final String code;
  final String tags;

  /// Pinned snippets are shown on the home tab.
  final bool pinned;

  List<String> get tagList => [
        for (final tag in tags.split(RegExp(r'[,\s]+')))
          if (tag.replaceAll('#', '').isNotEmpty) tag.replaceAll('#', ''),
      ];

  Snippet copyWith({bool? pinned}) => Snippet(
        id: id,
        title: title,
        code: code,
        tags: tags,
        pinned: pinned ?? this.pinned,
      );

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
        pinned: json['pinned'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() =>
      {
        'id': id,
        'title': title,
        'code': code,
        'tags': tags,
        'pinned': pinned,
      };
}
