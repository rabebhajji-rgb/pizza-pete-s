import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // IP mte3 el PC (tkhdem biha fil telephone réel).
  static const String _pcIp = '192.168.1.15';

  // Mettre true ken tkhdem 3la telephone réel, false 3la emulateur
  static const bool _useRealDevice = false;

  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:5000/api';
    if (_useRealDevice) return 'http://$_pcIp:5000/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:5000/api';
    return 'http://localhost:5000/api'; // iOS Simulator
  }

  static const Duration _timeout = Duration(seconds: 15);

  // Headers avec JWT (on envoie les 2 formats courants)
  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
      if (token != null) 'x-auth-token': token,
    };
  }

  // Connexion (Login)
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(_timeout);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        if (data['token'] != null) {
          await prefs.setString('token', data['token']);
        }
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? data['msg'] ?? 'Erreur de connexion',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // Inscription (Register)
  static Future<Map<String, dynamic>> register(
      Map<String, dynamic> userData) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(userData),
          )
          .timeout(_timeout);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();
        if (data['token'] != null) {
          await prefs.setString('token', data['token']);
        }
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ??
              data['msg'] ??
              'Erreur lors de l\'inscription',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // ====== COMMANDES ======

  // Valider une commande (POST /api/orders)
  static Future<Map<String, dynamic>> createOrder(
      Map<String, dynamic> order) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/orders'),
            headers: await _authHeaders(),
            body: jsonEncode(order),
          )
          .timeout(_timeout);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': data};
      }
      return {
        'success': false,
        'message': (data is Map ? (data['message'] ?? data['msg']) : null) ??
            'Erreur lors de la commande',
      };
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // Historique (GET /api/orders)
  static Future<Map<String, dynamic>> getOrders() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/orders'),
            headers: await _authHeaders(),
          )
          .timeout(_timeout);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data is List) {
        return {
          'success': true,
          'data': data.cast<Map<String, dynamic>>(),
        };
      }
      return {
        'success': false,
        'message': (data is Map ? (data['message'] ?? data['msg']) : null) ??
            'Erreur lors de la récupération des commandes',
      };
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // La commande favorite (ou null s'il n'y en a pas)
  static Future<Map<String, dynamic>> getFavoriteOrder() async {
    final result = await getOrders();
    if (result['success'] != true) return result;

    final orders = result['data'] as List<Map<String, dynamic>>;
    Map<String, dynamic>? fav;
    for (final o in orders) {
      if (o['isFavorite'] == true) {
        fav = o;
        break;
      }
    }
    return {'success': true, 'data': fav};
  }

  // Basculer favori (PUT /api/orders/:id/favorite)
  static Future<Map<String, dynamic>> toggleFavorite(String orderId) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/orders/$orderId/favorite'),
            headers: await _authHeaders(),
          )
          .timeout(_timeout);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      }
      return {
        'success': false,
        'message': (data is Map ? data['message'] : null) ??
            'Erreur lors de la mise à jour du favori',
      };
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // ====== COMPTE ======

  // Infos de l'utilisateur connecté (GET /api/auth/me)
  static Future<Map<String, dynamic>> getMe() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/auth/me'),
            headers: await _authHeaders(),
          )
          .timeout(_timeout);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data is Map) {
        return {'success': true, 'data': Map<String, dynamic>.from(data)};
      }
      return {
        'success': false,
        'message': (data is Map ? (data['message'] ?? data['msg']) : null) ??
            'Erreur lors du chargement du compte',
      };
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // Modifier les infos (PUT /api/auth/me), y compris 'phone'
  static Future<Map<String, dynamic>> updateMe(
      Map<String, dynamic> body) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/auth/me'),
            headers: await _authHeaders(),
            body: jsonEncode(body),
          )
          .timeout(_timeout);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data is Map) {
        return {'success': true, 'data': Map<String, dynamic>.from(data)};
      }
      return {
        'success': false,
        'message': (data is Map ? (data['message'] ?? data['msg']) : null) ??
            'Erreur lors de la mise à jour',
      };
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // Récupérer le token JWT
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Déconnexion (Logout)
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}