import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/mascota.dart';

class MascotaService {
  // URL de la API en producción
  static const String baseUrl = 'https://api-mascotas-4i9z.onrender.com';

  // CREATE
  static Future<Mascota> createMascota(Mascota mascota) async {
    final response = await http.post(
      Uri.parse('$baseUrl/mascotas/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(mascota.toJson()),
    );

    if (response.statusCode == 200) {
      return Mascota.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Error al crear mascota: ${response.statusCode} ${response.body}');
    }
  }

  // READ ALL
  static Future<List<Mascota>> getMascotas() async {
    final response = await http.get(Uri.parse('$baseUrl/mascotas/'));

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Mascota.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar mascotas: ${response.statusCode} ${response.body}');
    }
  }

  // READ BY ID
  static Future<Mascota?> getMascotaById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/mascotas/$id'));

    if (response.statusCode == 200) {
      return Mascota.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else if (response.statusCode == 404) {
      return null;
    } else {
      throw Exception('Error al cargar mascota: ${response.statusCode} ${response.body}');
    }
  }

  // UPDATE
  static Future<int> updateMascota(Mascota mascota) async {
    final response = await http.put(
      Uri.parse('$baseUrl/mascotas/${mascota.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(mascota.toJson()),
    );

    if (response.statusCode == 200) {
      return 1; // 1 row updated
    } else if (response.statusCode == 404) {
      return 0; // Not found
    } else {
      throw Exception('Error al actualizar mascota: ${response.statusCode} ${response.body}');
    }
  }

  // DELETE
  static Future<int> deleteMascota(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/mascotas/$id'));

    if (response.statusCode == 200) {
      return 1; // 1 row deleted
    } else if (response.statusCode == 404) {
      return 0; // Not found
    } else {
      throw Exception('Error al eliminar mascota: ${response.statusCode} ${response.body}');
    }
  }
}
