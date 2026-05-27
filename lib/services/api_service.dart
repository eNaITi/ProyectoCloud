import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {

  // LOGIN → POST /api/token/
  static Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/token/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final String accessToken = data['access'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', accessToken);
      return data;
    } else {
      throw Exception('Credenciales incorrectas');
    }
  }

  // PERFIL → GET /api/pacientes/mi_perfil/
  static Future<Map<String, dynamic>> obtenerMiPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');
    if (token == null) throw Exception('No hay sesión iniciada');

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

  // DOCTORES → GET /api/doctores/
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

  // LISTAR RESERVAS → GET /api/reservas/
  static Future<List<dynamic>> getReservas() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');
    if (token == null) throw Exception('No hay sesión iniciada');

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/reservas/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['results'] ?? data;
    } else {
      throw Exception('Error al obtener reservas');
    }
  }

  // CREAR RESERVA → POST /api/reservas/
  static Future<Map<String, dynamic>> crearReserva({
    required int doctorId,
    required String fechaHora,   // formato: "2024-12-25T10:30:00"
    required String razonConsulta,
    String notas = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');
    if (token == null) throw Exception('No hay sesión iniciada');

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/reservas/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'doctor': doctorId,
        'fecha_hora': fechaHora,
        'razon_consulta': razonConsulta,
        'notas': notas,
        // 'paciente' lo asigna Django automáticamente desde el token
        // 'estado' lo asigna Django con valor por defecto
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error.toString());
    }
  }

  // CANCELAR RESERVA → PATCH /api/reservas/{id}/
  static Future<void> cancelarReserva(int reservaId) async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');
    if (token == null) throw Exception('No hay sesión iniciada');

    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/api/reservas/$reservaId/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'estado': 'cancelada'}),
    );

    if (response.statusCode != 200) {
      throw Exception('Error al cancelar la reserva');
    }
  }

  // CERRAR SESIÓN → elimina el token guardado
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }
}