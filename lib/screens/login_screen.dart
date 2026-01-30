import 'package:flutter/material.dart';
import 'fan_list_screen.dart';
import '../services/atomberg_api.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _apiController = TextEditingController();
  final _refreshController = TextEditingController();
  bool loading = false;

  void login() async {
    setState(() => loading = true);
    final api = AtombergApi(
      apiKey: _apiController.text,
      refreshToken: _refreshController.text,
    );
    try {
      await api.getAccessToken();

      // Save credentials locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('apiKey', _apiController.text);
      await prefs.setString('refreshToken', _refreshController.text);

      Fluttertoast.showToast(msg: 'Login successful');

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => FanListScreen(api: api)),
      );
    } catch (e) {
      Fluttertoast.showToast(msg: 'Login failed: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _checkSavedCredentials();
  }

  void _checkSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('apiKey');
    final refreshToken = prefs.getString('refreshToken');
    if (apiKey != null && refreshToken != null) {
      final api = AtombergApi(apiKey: apiKey, refreshToken: refreshToken);
      try {
        await api.getAccessToken();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => FanListScreen(api: api)),
        );
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Atomberg Fan Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _apiController,
              decoration: InputDecoration(labelText: 'API Key'),
            ),
            TextField(
              controller: _refreshController,
              decoration: InputDecoration(labelText: 'Refresh Token'),
            ),
            SizedBox(height: 20),
            loading
                ? CircularProgressIndicator()
                : ElevatedButton(onPressed: login, child: Text('Login')),
          ],
        ),
      ),
    );
  }
}
