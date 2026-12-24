import 'dart:typed_data';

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
