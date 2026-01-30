class Fan {
  final String deviceId;
  final String name;
  final String room;
  final String model;
  final String series;
  final String color;

  // Device state (filled later)
  bool power;
  int speed;
  bool sleepMode;
  bool led;

  Fan({
    required this.deviceId,
    required this.name,
    required this.room,
    required this.model,
    required this.series,
    required this.color,
    this.power = false,
    this.speed = 1,
    this.sleepMode = false,
    this.led = false,
  });

  factory Fan.fromJson(Map<String, dynamic> json) {
    return Fan(
      deviceId: json['device_id'],
      name: json['name'] ?? 'Fan',
      room: json['room'] ?? '',
      model: json['model'] ?? '',
      series: json['series'] ?? '',
      color: json['color'] ?? '',
    );
  }
}
