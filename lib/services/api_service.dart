import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  // LOGIN → POST /api/token/
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/token/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // 1. Extraer el token de la respuesta de Django
      final String accessToken = data['access'];

      // 2. Guardarlo en la memoria del celular
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', accessToken);

      return data;
    } else {
      throw Exception('Credenciales incorrectas');
    }
  }

  // OBTENER PERFIL DEL PACIENTE LOGUEADO → GET /api/pacientes/mi_perfil/
  static Future<Map<String, dynamic>> obtenerMiPerfil() async {
    // 1. Recuperar el token guardado
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');

    if (token == null) {
      throw Exception('No hay sesión iniciada');
    }

    // 2. Adjuntarlo en los headers como "Bearer [token]"
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/pacientes/mi_perfil/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener el perfil');
    }
  }

  // OBTENER LISTA DE DOCTORES → GET /api/doctors/
  static Future<List<dynamic>> getDoctors() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/doctores/'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['results'] ?? data;
    } else {
      throw Exception('Error al obtener doctores');
    }
  }

  // CERRAR SESIÓN → elimina el token guardado
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }
}
