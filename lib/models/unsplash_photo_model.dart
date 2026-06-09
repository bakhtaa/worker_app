class UnsplashPhoto {
  final String id;
  final String thumbUrl;
  final String regularUrl;
  final String fullUrl;
  final String authorName;
  final String description;

  UnsplashPhoto({
    required this.id,
    required this.thumbUrl,
    required this.regularUrl,
    required this.fullUrl,
    required this.authorName,
    required this.description,
  });

  factory UnsplashPhoto.fromJson(Map<String, dynamic> json) {
    return UnsplashPhoto(
      id:          json['id'],
      thumbUrl:    json['urls']['thumb'],
      regularUrl:  json['urls']['regular'],
      fullUrl:     json['urls']['full'],
      authorName:  json['user']['name'] ?? 'Unknown',
      description: json['alt_description'] ?? json['description'] ?? '',
    );
  }
}