import 'package:burrfy_kitchen/core/utils/helpers/image_url_helper.dart';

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
      logoUrl: ImageUrlHelper.restaurant(_nonEmpty(data['logo'])),
      coverPhotoUrl: ImageUrlHelper.restaurantCover(
        _nonEmpty(data['cover_photo']),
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

  static double _asDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }
}
