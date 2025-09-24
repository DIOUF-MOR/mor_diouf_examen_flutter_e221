import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class ApiService {
  static const String baseUrl = 'https://api-exam-flutter-l3.smartek.sn/api';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> login(String email, String motDePasse) async {
    try {
      final cleanEmail = email.trim();
      final cleanPassword = motDePasse.trim();
      final body = json.encode({
        'email': cleanEmail,
        'motDePasse': cleanPassword,
      });

      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['token'] == null) {
          throw Exception('Token manquant dans la réponse');
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        return data;
      } else {
        try {
          final errorData = json.decode(response.body);
          throw Exception(errorData['message'] ?? 'Login failed');
        } catch (_) {
          throw Exception('Login failed: ${response.body}');
        }
      }
    } catch (e) {
      print('🚨 Erreur lors de la connexion: $e');
      rethrow;
    }
  }

  static Future<List<Product>> getProducts() async {
    final headers = await getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
        final List<dynamic> productsData = jsonResponse['data'];
        return productsData.map((json) => Product.fromJson(json)).toList();
      }
      return [];
    } else {
      throw Exception('Failed to load products: ${response.body}');
    }
  }

  // Backward compatibility: return raw dynamic data for existing screens
  static Future<List<dynamic>> getProductsRaw() async {
    final headers = await getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
        return jsonResponse['data'];
      }
      return [];
    } else {
      throw Exception('Failed to load products: ${response.body}');
    }
  }

  static Future<Product> getProduct(String id) async {
    final headers = await getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/products/$id'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
        return Product.fromJson(jsonResponse['data']);
      }
      throw Exception('Product not found');
    } else {
      throw Exception('Failed to load product');
    }
  }

  // Backward compatibility: return raw dynamic data
  static Future<Map<String, dynamic>> getProductRaw(String id) async {
    final headers = await getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/products/$id'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
        return jsonResponse['data'];
      }
      throw Exception('Product not found');
    } else {
      throw Exception('Failed to load product');
    }
  }

  static Future<Product> createProduct(Map<String, dynamic> data) async {
    final headers = await getHeaders();
    final body = {
      'nom': data['name'] ?? data['nom'],
      'description': data['description'],
      'prix': data['price'] ?? data['prix'],
      'categorie': data['category'] ?? data['categorie'] ?? 'general',
      'stock': data['stock'] ?? 10,
    };

    // Handle images - if it's a simple URL string, convert to expected format
    if (data['images'] != null) {
      if (data['images'] is String) {
        // For backward compatibility with URL strings
        body['imageUrl'] = data['images'];
      } else if (data['images'] is List) {
        body['images'] = data['images'];
      }
    }

    final response = await http.post(
      Uri.parse('$baseUrl/products'),
      headers: headers,
      body: json.encode(body),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final productData = jsonResponse['data'] ?? jsonResponse;
      return Product.fromJson(productData);
    } else {
      throw Exception('Failed to create product: ${response.body}');
    }
  }

  static Future<Product> updateProduct(String id, Map<String, dynamic> data) async {
    final headers = await getHeaders();
    final body = {
      'nom': data['name'] ?? data['nom'],
      'description': data['description'],
      'prix': data['price'] ?? data['prix'],
      'categorie': data['category'] ?? data['categorie'] ?? 'general',
      'stock': data['stock'] ?? 10,
    };

    // Handle images
    if (data['images'] != null) {
      if (data['images'] is String) {
        body['imageUrl'] = data['images'];
      } else if (data['images'] is List) {
        body['images'] = data['images'];
      }
    }

    final response = await http.put(
      Uri.parse('$baseUrl/products/$id'),
      headers: headers,
      body: json.encode(body),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final productData = jsonResponse['data'] ?? jsonResponse;
      return Product.fromJson(productData);
    } else {
      throw Exception('Failed to update product: ${response.body}');
    }
  }

  // Backward compatibility methods for raw data
  static Future<Map<String, dynamic>> createProductRaw(Map<String, dynamic> data) async {
    final headers = await getHeaders();
    final body = {
      'nom': data['name'] ?? data['nom'],
      'description': data['description'],
      'prix': data['price'] ?? data['prix'],
      'categorie': data['category'] ?? data['categorie'] ?? 'general',
      'stock': data['stock'] ?? 10,
    };

    if (data['images'] != null) {
      if (data['images'] is String) {
        body['imageUrl'] = data['images'];
      } else if (data['images'] is List) {
        body['images'] = data['images'];
      }
    }

    final response = await http.post(
      Uri.parse('$baseUrl/products'),
      headers: headers,
      body: json.encode(body),
    );
    print(response.body);
    if (response.statusCode == 201 || response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return jsonResponse['data'] ?? jsonResponse;
    } else {
      throw Exception('Failed to create product: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> updateProductRaw(String id, Map<String, dynamic> data) async {
    final headers = await getHeaders();
    final body = {
      'nom': data['name'] ?? data['nom'],
      'description': data['description'],
      'prix': data['price'] ?? data['prix'],
      'categorie': data['category'] ?? data['categorie'] ?? 'general',
      'stock': data['stock'] ?? 10,
    };

    if (data['images'] != null) {
      if (data['images'] is String) {
        body['imageUrl'] = data['images'];
      } else if (data['images'] is List) {
        body['images'] = data['images'];
      }
    }

    final response = await http.put(
      Uri.parse('$baseUrl/products/$id'),
      headers: headers,
      body: json.encode(body),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return jsonResponse['data'] ?? jsonResponse;
    } else {
      throw Exception('Failed to update product: ${response.body}');
    }
  }

  static Future<void> deleteProduct(String id) async {
    final headers = await getHeaders();

    final response = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: headers,
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete product: ${response.body}');
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}