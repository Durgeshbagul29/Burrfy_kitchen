class UpdateFcmTokenRequest {
  const UpdateFcmTokenRequest({
    required this.fcmToken,
    this.deviceId,
    this.deviceName,
  });

  final String fcmToken;
  final String? deviceId;
  final String? deviceName;

  Map<String, dynamic> toJson({bool vendorOnly = false}) => <String, dynamic>{
        'fcm_token': fcmToken,
        if (!vendorOnly && deviceId != null) 'device_id': deviceId,
        if (!vendorOnly && deviceName != null) 'device_name': deviceName,
      };
}
