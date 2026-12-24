/// Request payload for `POST /api/v1/kitchen/auth/login`.
class LoginRequest {
  const LoginRequest({
    required this.email,
    required this.password,
    this.deviceId,
    this.deviceName,
    this.fcmToken,
  });

  final String email;
  final String password;
  final String? deviceId;
  final String? deviceName;
  final String? fcmToken;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'email': email,
        'password': password,
        if (deviceId != null) 'device_id': deviceId,
        if (deviceName != null) 'device_name': deviceName,
        if (fcmToken != null) 'fcm_token': fcmToken,
      };
}
