import 'dart:convert';
import 'package:http/http.dart' as http;
import 'ride_model.dart';

class ApiService {
  // ---------------------------------------------------------
  // IMPORTANT: UNCOMMENT THE LINE FOR YOUR DEVICE TYPE
  // ---------------------------------------------------------

  // OPTION A: If using Android Emulator (The Pixel phone on screen)
  static const String baseUrl = "http://10.0.2.2:3000/api/rides";

  // OPTION B: If using Chrome / Web Browser
  // static const String baseUrl = "http://localhost:3000/api/rides";

  // OPTION C: If using a REAL Physical Phone (Use your PC's IP)
  // static const String baseUrl = "http://192.168.1.5:3000/api/rides";

  static Future<List<Ride>> getRides() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => Ride.fromJson(item)).toList();
      } else {
        throw Exception("Failed to load rides");
      }
    } catch (e) {
      throw Exception("Connection Failed. Is 'node server.js' running?");
    }
  }

  static Future<bool> addRide(Ride ride) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(ride.toJson()),
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> deleteRide(int id) async {
    try {
      final response = await http.delete(Uri.parse("$baseUrl/$id"));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}