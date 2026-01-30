import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/fan.dart';

class AtombergApi {
  static const _baseUrl = 'https://api.developer.atomberg-iot.com/v1';
  final String apiKey;
  final String refreshToken;
  String? accessToken;

  AtombergApi({required this.apiKey, required this.refreshToken});

  Future<void> getAccessToken() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/get_access_token'),
      headers: {'Authorization': 'Bearer $refreshToken', 'x-api-key': apiKey},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      accessToken = data['message']['access_token'];

      print('Access Token Generated Successfully');
      print('Access Token: $accessToken');
    } else {
      throw Exception('Failed to get access token');
    }
  }

  Future<List<Fan>> getFanList() async {
    if (accessToken == null) {
      await getAccessToken();
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/get_list_of_devices'),
      headers: {'Authorization': 'Bearer $accessToken', 'x-api-key': apiKey},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('Fan List Response:');
      print(data);

      final devices = data['message']?['devices_list'];

      if (devices == null || devices is! List || devices.isEmpty) {
        throw Exception('No devices found');
      }

      return devices.map<Fan>((e) => Fan.fromJson(e)).toList();
    } else if (response.statusCode == 401) {
      await getAccessToken();
      return getFanList();
    } else if (response.statusCode == 403) {
      throw Exception('Developer mode disabled');
    } else {
      throw Exception('Failed to load fans (${response.statusCode})');
    }
  }

  Future<void> sendCommand(
    String deviceId,
    Map<String, dynamic> command,
  ) async {
    if (accessToken == null) {
      await getAccessToken();
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/send_command'),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'x-api-key': apiKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'device_id': deviceId, 'command': command}),
    );

    if (response.statusCode == 200) {
      // print('Command sent successfully');
      return;
    }

    if (response.statusCode == 401) {
      await getAccessToken();
      return sendCommand(deviceId, command);
    }

    throw Exception('Failed to send command');
  }
}
