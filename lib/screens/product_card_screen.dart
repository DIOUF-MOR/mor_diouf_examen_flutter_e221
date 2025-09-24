import 'package:flutter/material.dart';

// Updated Product Card Widget to handle new API response format
class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onTap;
  final int? index;

  const ProductCard({
    Key? key,
    required this.product,
    required this.onTap,
    this.index,
  }) : super(key: key);

  // Helper method to get first image URL from new format
  String? _getImageUrl() {
    final images = product['images'];
    if (images != null && images is List && images.isNotEmpty) {
      final firstImage = images.first;
      if (firstImage is Map<String, dynamic>) {
        final url = firstImage['url'];
        if (url != null && url.isNotEmpty) {
          const baseUrl = 'https://api-exam-flutter-l3.smartek.sn';
          if (url.startsWith('http')) {
            return url;
          }
          return '$baseUrl$url';
        }
      } else if (firstImage is String) {
        // Backward compatibility for direct URL strings
        return firstImage;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _getImageUrl();
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final colorIndex = index ?? 0;

    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.grey[50]!,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image section
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    color: hasImage ? null : Colors.primaries[colorIndex % Colors.primaries.length].withOpacity(0.1),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Stack(
                      children: [
                        // Image or placeholder
                        if (hasImage)
                          Image.network(
                            imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.primaries[colorIndex % Colors.primaries.length].withOpacity(0.1),
                                child: Center(
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    size: 48,
                                    color: Colors.primaries[colorIndex % Colors.primaries.length].withOpacity(0.6),
                                  ),
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.grey[100],
                                child: Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                          : null,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.primaries[colorIndex % Colors.primaries.length],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                        else
                          Center(
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              size: 48,
                              color: Colors.primaries[colorIndex % Colors.primaries.length].withOpacity(0.6),
                            ),
                          ),

                        // Stock badge
                        if (product['stock'] != null)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: (product['stock'] ?? 0) > 0
                                    ? Colors.green
                                    : Colors.red,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: ((product['stock'] ?? 0) > 0 ? Colors.green : Colors.red)
                                        .withOpacity(0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                '${product['stock']}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // Product info section
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product name
                          Text(
                            product['nom'] ?? 'Sans nom',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),

                          // Category
                          if (product['categorie'] != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.primaries[colorIndex % Colors.primaries.length].withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _formatCategory(product['categorie']),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.primaries[colorIndex % Colors.primaries.length],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),

                      // Price
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${product['prix'] ?? '0'}',
                                  style: const TextStyle(
                                    color: Color(0xFF667eea),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const Text(
                                  'FCFA',
                                  style: TextStyle(
                                    color: Color(0xFF667eea),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Quick action button
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF667eea).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Color(0xFF667eea),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCategory(String category) {
    switch (category.toLowerCase()) {
      case 'electronique':
        return 'Électronique';
      case 'vetements':
        return 'Vêtements';
      case 'beaute':
        return 'Beauté';
      case 'general':
        return 'Général';
      default:
        return category[0].toUpperCase() + category.substring(1);
    }
  }
}

// Compact version for list view
class ProductListTile extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onTap;
  final int? index;

  const ProductListTile({
    Key? key,
    required this.product,
    required this.onTap,
    this.index,
  }) : super(key: key);

  String? _getImageUrl() {
    final images = product['images'];
    if (images != null && images is List && images.isNotEmpty) {
      final firstImage = images.first;
      if (firstImage is Map<String, dynamic>) {
        final url = firstImage['url'];
        if (url != null && url.isNotEmpty) {
          const baseUrl = 'https://api-exam-flutter-l3.smartek.sn';
          if (url.startsWith('http')) {
            return url;
          }
          return '$baseUrl$url';
        }
      } else if (firstImage is String) {
        return firstImage;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _getImageUrl();
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final colorIndex = index ?? 0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 60,
                  height: 60,
                  color: hasImage ? null : Colors.primaries[colorIndex % Colors.primaries.length].withOpacity(0.1),
                  child: hasImage
                      ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.shopping_bag_outlined,
                        size: 30,
                        color: Colors.primaries[colorIndex % Colors.primaries.length].withOpacity(0.6),
                      );
                    },
                  )
                      : Icon(
                    Icons.shopping_bag_outlined,
                    size: 30,
                    color: Colors.primaries[colorIndex % Colors.primaries.length].withOpacity(0.6),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Product info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['nom'] ?? 'Sans nom',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    if (product['description'] != null && product['description'].isNotEmpty)
                      Text(
                        product['description'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (product['categorie'] != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.primaries[colorIndex % Colors.primaries.length].withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _formatCategory(product['categorie']),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.primaries[colorIndex % Colors.primaries.length],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        if (product['categorie'] != null) const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: (product['stock'] ?? 0) > 0
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Stock: ${product['stock'] ?? 0}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: (product['stock'] ?? 0) > 0
                                  ? Colors.green[700]
                                  : Colors.red[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Price
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${product['prix'] ?? '0'}',
                    style: const TextStyle(
                      color: Color(0xFF667eea),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'FCFA',
                    style: TextStyle(
                      color: Color(0xFF667eea),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCategory(String category) {
    switch (category.toLowerCase()) {
      case 'electronique':
        return 'Électronique';
      case 'vetements':
        return 'Vêtements';
      case 'beaute':
        return 'Beauté';
      case 'general':
        return 'Général';
      default:
        return category[0].toUpperCase() + category.substring(1);
    }
  }
}