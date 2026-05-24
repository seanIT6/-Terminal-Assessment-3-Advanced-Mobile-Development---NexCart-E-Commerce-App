class LoginDevice {
  const LoginDevice({
    required this.deviceName,
    required this.lastActivity,
    required this.location,
    required this.isCurrent,
  });

  final String deviceName;
  final String lastActivity;
  final String location;
  final bool isCurrent;
}
