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
