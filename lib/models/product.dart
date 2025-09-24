// lib/models/product.dart
class Product {
  final String id;
  final String nom;
  final String description;
  final double prix;
  final String categorie;
  final int stock;
  final List<ProductImage> images;
  final String? proprietaire;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    required this.nom,
    required this.description,
    required this.prix,
    required this.categorie,
    required this.stock,
    required this.images,
    this.proprietaire,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle images array - convert to ProductImage objects
    List<ProductImage> imagesList = [];
    if (json['images'] != null && json['images'] is List) {
      imagesList = (json['images'] as List)
          .map((img) => ProductImage.fromJson(img))
          .toList();
    }

    return Product(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      nom: json['nom'] ?? '',
      description: json['description'] ?? '',
      prix: (json['prix'] ?? 0).toDouble(),
      categorie: json['categorie'] ?? 'general',
      stock: json['stock'] ?? 0,
      images: imagesList,
      proprietaire: json['proprietaire']?.toString(),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'description': description,
      'prix': prix,
      'categorie': categorie,
      'stock': stock,
      'images': images.map((img) => img.toJson()).toList(),
      'proprietaire': proprietaire,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Helper method to get the first image URL
  String? get firstImageUrl {
    if (images.isNotEmpty) {
      return images.first.fullUrl;
    }
    return null;
  }

  // Helper method to check if product has images
  bool get hasImages => images.isNotEmpty;
}

class ProductImage {
  final String filename;
  final String originalName;
  final String mimetype;
  final int size;
  final String url;

  ProductImage({
    required this.filename,
    required this.originalName,
    required this.mimetype,
    required this.size,
    required this.url,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      filename: json['filename'] ?? '',
      originalName: json['originalName'] ?? '',
      mimetype: json['mimetype'] ?? '',
      size: json['size'] ?? 0,
      url: json['url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'filename': filename,
      'originalName': originalName,
      'mimetype': mimetype,
      'size': size,
      'url': url,
    };
  }

  // Get full URL (assuming base URL needs to be prepended)
  String get fullUrl {
    const baseUrl = 'https://api-exam-flutter-l3.smartek.sn';
    if (url.startsWith('http')) {
      return url;
    }
    return '$baseUrl$url';
  }
}