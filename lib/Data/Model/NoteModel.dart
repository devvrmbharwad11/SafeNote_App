class Note {
  final String id;
  String title;
  String folder;
  String encryptedContent;
  DateTime lastModified;
  String? imagePath;

  Note({
    required this.id,
    required this.title,
    required this.folder,
    required this.encryptedContent,
    required this.lastModified,
    this.imagePath,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'folder': folder,
    'encryptedContent': encryptedContent,
    'lastModified': lastModified.toIso8601String(),
    'imagePath': imagePath,
  };

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      title: json['title'] as String,
      folder: json['folder'] as String? ?? 'note',
      encryptedContent: json['encryptedContent'] as String,
      lastModified: DateTime.parse(json['lastModified'] as String),
      imagePath: json['imagePath'] as String?,
    );
  }
}