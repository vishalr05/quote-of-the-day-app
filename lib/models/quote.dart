class Quote {
  const Quote({
    required this.content,
    required this.author,
    this.id,
  });

  final String content;
  final String author;
  final String? id;

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['_id'] as String?,
      content: json['content'] as String? ?? '',
      author: json['author'] as String? ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'author': author,
      };

  factory Quote.fromStoredJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id'] as String?,
      content: json['content'] as String? ?? '',
      author: json['author'] as String? ?? 'Unknown',
    );
  }

  String get shareText => '"$content"\n\n— $author';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Quote &&
          runtimeType == other.runtimeType &&
          content == other.content &&
          author == other.author;

  @override
  int get hashCode => Object.hash(content, author);
}
