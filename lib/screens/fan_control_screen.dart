import 'package:flutter/material.dart';
import '../services/atomberg_api.dart';
import '../models/fan.dart';
import 'package:fluttertoast/fluttertoast.dart';

class FanControlScreen extends StatefulWidget {
  final AtombergApi api;
  final Fan fan;
  const FanControlScreen({super.key, required this.api, required this.fan});

  @override
  State<FanControlScreen> createState() => _FanControlScreenState();
}

class _FanControlScreenState extends State<FanControlScreen> {
  late Fan fan;

  @override
  void initState() {
    super.initState();
    fan = widget.fan;
  }

  void sendCommand(Map<String, dynamic> command) async {
    try {
      await widget.api.sendCommand(fan.deviceId, command);
      Fluttertoast.showToast(msg: 'Command sent');
    } catch (e) {
      Fluttertoast.showToast(msg: 'Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(fan.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SwitchListTile(
              title: Text('Power'),
              value: fan.power,
              onChanged: (val) {
                setState(() => fan.power = val);
                sendCommand({'power': val});
              },
            ),
            Row(
              children: [
                Text('Speed:'),
                Expanded(
                  child: Slider(
                    value: fan.speed.toDouble(),
                    min: 1,
                    max: 6,
                    divisions: 5,
                    label: fan.speed.toString(),
                    onChanged: (val) {
                      setState(() => fan.speed = val.toInt());
                    },
                    onChangeEnd: (val) => sendCommand({'speed': val.toInt()}),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              title: Text('Sleep Mode'),
              value: fan.sleepMode,
              onChanged: (val) {
                setState(() => fan.sleepMode = val);
                sendCommand({'sleep': val});
              },
            ),
            SwitchListTile(
              title: Text('LED'),
              value: fan.led,
              onChanged: (val) {
                setState(() => fan.led = val);
                sendCommand({'led': val});
              },
            ),
          ],
        ),
      ),
    );
  }
}
