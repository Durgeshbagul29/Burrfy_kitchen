import 'menu_json_utils.dart';

class AttributeModel {
  const AttributeModel({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory AttributeModel.fromJson(Map<String, dynamic> json) => AttributeModel(
        id: asInt(json['id']) ?? 0,
        name: (json['name'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
      };
}
