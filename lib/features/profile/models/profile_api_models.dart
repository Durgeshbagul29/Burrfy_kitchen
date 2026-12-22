import 'dart:typed_data';

import 'package:burrfy_kitchen/core/config/app_config.dart';

class KycDocumentData {
  const KycDocumentData({
    required this.bytes,
    required this.contentType,
  });

  final Uint8List bytes;
  final String contentType;

  bool get isPdf =>
      contentType.toLowerCase().contains('pdf') ||
      (bytes.length >= 4 &&
          bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46);

  bool get isImage => contentType.toLowerCase().startsWith('image/');
}

class UpdateProfileRequest {
  const UpdateProfileRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phone;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'f_name': firstName,
        'l_name': lastName,
        'email': email,
        'phone': phone,
      };
}

class BusinessSetupRequest {
  const BusinessSetupRequest({
    required this.delivery,
    required this.takeAway,
    required this.scheduleOrder,
    required this.tiffinService,
    required this.veg,
    required this.nonVeg,
    required this.minimumOrder,
    required this.deliveryCharge,
    required this.tiffinCancelDaysInAdvance,
    required this.openingTime,
    required this.closingTime,
    this.offDay = '',
    this.gstStatus = false,
    this.gst = '',
  });

  final bool delivery;
  final bool takeAway;
  final bool scheduleOrder;
  final bool tiffinService;
  final bool veg;
  final bool nonVeg;
  final double minimumOrder;
  final double deliveryCharge;
  final int tiffinCancelDaysInAdvance;
  final String openingTime;
  final String closingTime;
  final String offDay;
  final bool gstStatus;
  final String gst;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'delivery': delivery,
        'take_away': takeAway,
        'schedule_order': scheduleOrder,
        'tiffin_service': tiffinService,
        'veg': veg,
        'non_veg': nonVeg,
        'minimum_order': minimumOrder,
        'delivery_charge': deliveryCharge,
        'tiffin_cancel_days_in_advance': tiffinCancelDaysInAdvance,
        'opening_time': openingTime,
        'closeing_time': closingTime,
        'off_day': offDay,
        'gst_status': gstStatus,
        'gst': gst,
      };
}

class ScheduleSlotRequest {
  const ScheduleSlotRequest({
    required this.day,
    required this.openingTime,
    required this.closingTime,
  });

  final int day;
  final String openingTime;
  final String closingTime;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'day': day,
        'opening_time': openingTime,
        'closing_time': closingTime,
      };
}

class ShopProfileModel {
  const ShopProfileModel({
    required this.id,
    required this.name,
    required this.address,
    required this.contact,
    this.email,
    this.logoUrl,
    this.coverPhotoUrl,
    this.adminCommission = 0,
    this.tax = 0,
    this.foodLicenceNo,
    this.gstNo,
    this.aadharNumber,
    this.hasAadharNumber = false,
    this.foodLicenseDocumentUrl,
    this.aadharFrontImageUrl,
    this.aadharBackImageUrl,
    this.raw = const <String, dynamic>{},
  });

  final String id;
  final String name;
  final String address;
  final String contact;
  final String? email;
  final String? logoUrl;
  final String? coverPhotoUrl;
  final double adminCommission;
  final double tax;
  final String? foodLicenceNo;
  final String? gstNo;
  final String? aadharNumber;
  final bool hasAadharNumber;
  final String? foodLicenseDocumentUrl;
  final String? aadharFrontImageUrl;
  final String? aadharBackImageUrl;
  final Map<String, dynamic> raw;

  factory ShopProfileModel.fromJson(dynamic json) {
    final map = json is Map<String, dynamic>
        ? json
        : Map<String, dynamic>.from(json as Map);
    final data = map['shop'] is Map
        ? Map<String, dynamic>.from(map['shop'] as Map)
        : map['data'] is Map
            ? Map<String, dynamic>.from(map['data'] as Map)
            : map;
    final docs = data['documents'] is Map
        ? Map<String, dynamic>.from(data['documents'] as Map)
        : const <String, dynamic>{};

    return ShopProfileModel(
      id: (data['id'] ?? '').toString(),
      name: (data['name'] ?? '').toString(),
      address: (data['address'] ?? '').toString(),
      contact: (data['phone'] ?? data['contact'] ?? '').toString(),
      email: _nonEmpty(data['email']),
      logoUrl: _resolveImageUrl(
        _nonEmpty(data['logo']),
        subFolder: 'restaurant',
      ),
      coverPhotoUrl: _resolveImageUrl(
        _nonEmpty(data['cover_photo']),
        subFolder: 'restaurant/cover',
      ),
      adminCommission: _asDouble(data['admin_commission'] ?? data['comission']),
      tax: _asDouble(data['tax']),
      foodLicenceNo: _nonEmpty(data['food_licence_no']),
      gstNo: _nonEmpty(data['gst_no']),
      aadharNumber: _nonEmpty(data['aadhar_number']),
      hasAadharNumber:
          data['has_aadhar_number'] == true || data['has_aadhar_number'] == 1,
      foodLicenseDocumentUrl: _nonEmpty(docs['food_license_document']),
      aadharFrontImageUrl: _nonEmpty(docs['aadhar_front_image']),
      aadharBackImageUrl: _nonEmpty(docs['aadhar_back_image']),
      raw: data,
    );
  }

  static String? _nonEmpty(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    if (s.isEmpty || s == 'null') return null;
    return s;
  }

  static String? _resolveImageUrl(String? raw, {required String subFolder}) {
    if (raw == null) return null;
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    final base = AppConfig.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final clean = raw.replaceAll(RegExp(r'^/+'), '');
    if (clean.startsWith('storage/')) {
      return '$base/$clean';
    }
    return '$base/storage/app/public/$subFolder/$clean';
  }

  static double _asDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }
}

class UpdateShopRequest {
  const UpdateShopRequest({
    required this.name,
    required this.address,
    required this.contact,
    required this.tax,
    this.foodLicenceNo,
    this.gstNo,
    this.aadharNumber,
    this.imagePath,
    this.photoPath,
    this.aadharFrontPath,
    this.aadharBackPath,
    this.foodLicenseDocumentPath,
  });

  final String name;
  final String address;
  final String contact;
  final String tax;
  final String? foodLicenceNo;
  final String? gstNo;
  final String? aadharNumber;
  final String? imagePath;
  final String? photoPath;
  final String? aadharFrontPath;
  final String? aadharBackPath;
  final String? foodLicenseDocumentPath;

  Map<String, dynamic> toFormFields() => <String, dynamic>{
        'name': name,
        'address': address,
        'contact': contact,
        'tax': tax,
        if (foodLicenceNo != null && foodLicenceNo!.trim().isNotEmpty)
          'food_licence_no': foodLicenceNo!.trim(),
        if (gstNo != null && gstNo!.trim().isNotEmpty) 'gst_no': gstNo!.trim(),
        if (aadharNumber != null &&
            aadharNumber!.trim().isNotEmpty &&
            !aadharNumber!.contains('*'))
          'aadhar_number': aadharNumber!.trim(),
      };

  Map<String, String> toFilePaths() {
    final files = <String, String>{};
    if (imagePath != null) files['image'] = imagePath!;
    if (photoPath != null) files['photo'] = photoPath!;
    if (aadharFrontPath != null) files['aadhar_front_image'] = aadharFrontPath!;
    if (aadharBackPath != null) files['aadhar_back_image'] = aadharBackPath!;
    if (foodLicenseDocumentPath != null) {
      files['food_license_document'] = foodLicenseDocumentPath!;
    }
    return files;
  }
}
