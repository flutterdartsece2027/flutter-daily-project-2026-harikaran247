// Model Class - Represents the structure of data from API
// This class maps JSON data from the API to Dart objects

class PicsumImage {
  final String id;
  final String author;
  final int width;
  final int height;
  final String url;
  final String downloadUrl;

  PicsumImage({
    required this.id,
    required this.author,
    required this.width,
    required this.height,
    required this.url,
    required this.downloadUrl,
  });

  // Factory constructor to create PicsumImage from JSON
  // JSON Parsing: Converting JSON (text format) to Dart objects
  factory PicsumImage.fromJson(Map<String, dynamic> json) {
    return PicsumImage(
      id: json['id'] ?? '',
      author: json['author'] ?? 'Unknown',
      width: json['width'] ?? 0,
      height: json['height'] ?? 0,
      url: json['url'] ?? '',
      downloadUrl: json['download_url'] ?? '',
    );
  }

  // Convert Dart object back to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author': author,
      'width': width,
      'height': height,
      'url': url,
      'download_url': downloadUrl,
    };
  }
}
