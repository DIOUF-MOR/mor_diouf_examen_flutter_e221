// lib/models/api_response.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

import '../services/api_service.dart';

class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final dynamic error;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic)? fromJsonT) {
    return ApiResponse<T>(
      success: json['success'] ?? true,
      message: json['message'],
      data: json['data'] != null && fromJsonT != null ? fromJsonT(json['data']) : json['data'],
      error: json['error'],
    );
  }
}

// ============================================
// EXEMPLE DE MODÈLE UTILISATEUR
// ============================================

class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

// ============================================
// STOCKAGE LOCAL DU TOKEN
// ============================================


class TokenStorage {
  static const String _tokenKey = 'auth_token';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<bool> hasToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_tokenKey);
  }
}

// ============================================
// INTERCEPTEUR POUR LOGGING (OPTIONNEL)
// ============================================


class LoggingInterceptor extends http.BaseClient {
  final http.Client _client = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    developer.log('📤 REQUEST: ${request.method} ${request.url}');
    developer.log('Headers: ${request.headers}');

    if (request is http.Request) {
      developer.log('Body: ${request.body}');
    }

    final response = await _client.send(request);

    developer.log('📥 RESPONSE: ${response.statusCode}');

    return response;
  }
}

// ============================================
// GESTION DES ERREURS RÉSEAU
// ============================================

class NetworkException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic originalError;

  NetworkException({
    required this.message,
    this.statusCode,
    this.originalError,
  });

  @override
  String toString() {
    if (statusCode != null) {
      return 'NetworkException: $message (Code: $statusCode)';
    }
    return 'NetworkException: $message';
  }
}

// ============================================
// PUBSPEC.YAML DEPENDENCIES
// ============================================

/*
Ajoutez ces dépendances dans votre pubspec.yaml:

dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0
  shared_preferences: ^2.2.2
  provider: ^6.1.1  # Optionnel pour state management

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
*/

// ============================================
// EXEMPLE D'INTÉGRATION AVEC PROVIDER
// ============================================


// ============================================
// MAIN.DART SETUP
// ============================================

/*

*/