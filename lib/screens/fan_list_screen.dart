import 'package:atomberg_mobile_app/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/atomberg_api.dart';
import '../models/fan.dart';
import 'fan_control_screen.dart';

class FanListScreen extends StatefulWidget {
  final AtombergApi api;
  const FanListScreen({super.key, required this.api});

  @override
  State<FanListScreen> createState() => _FanListScreenState();
}

class _FanListScreenState extends State<FanListScreen> {
  List<Fan> fans = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchFans();
  }

  void fetchFans() async {
    setState(() => loading = true);

    try {
      fans = await widget.api.getFanList();

      if (fans.isEmpty) {
        Fluttertoast.showToast(msg: 'No fans found');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
      fans = [];
    } finally {
      setState(() => loading = false);
    }
  }

  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('apiKey');
    await prefs.remove('refreshToken');
    Fluttertoast.showToast(msg: 'Logged out successfully');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Fans'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: fans.length,
              itemBuilder: (context, index) {
                final fan = fans[index];
                return ListTile(
                  title: Text(fan.name),
                  subtitle: Text(
                    'Speed: ${fan.speed} | Power: ${fan.power ? 'ON' : 'OFF'}',
                  ),
                  trailing: Icon(Icons.arrow_forward),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          FanControlScreen(api: widget.api, fan: fan),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
