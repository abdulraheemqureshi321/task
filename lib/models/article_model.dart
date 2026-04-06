class ArticleModel {
  final String title;
  final String description;
  final String url;
  final String urlToImage;
  final String publishedAt;
  final String category;

  ArticleModel({
    required this.title,
    required this.description,
    required this.url,
    required this.urlToImage,
    required this.publishedAt,
    required this.category,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json, String category) {
    return ArticleModel(
      title:       json['title']       ?? 'No Title',
      description: json['description'] ?? 'No Description',
      url:         json['url']         ?? '',
      urlToImage:  json['urlToImage']  ?? '',
      publishedAt: json['publishedAt'] ?? '',
      category:    category,
    );
  }
}