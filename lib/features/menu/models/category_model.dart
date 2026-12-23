import 'package:burrfy_kitchen/core/utils/helpers/image_url_helper.dart';
import 'menu_json_utils.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    this.image,
    this.parentId,
    this.status = 1,
    this.position = 0,
  });

  final int id;
  final String name;
  final String? image;
  final int? parentId;
  final int status;
  final int position;

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: asInt(json['id']) ?? 0,
        name: (json['name'] ?? '').toString(),
        image: ImageUrlHelper.category(
          (json['image_full_url'] ?? json['image'])?.toString(),
        ),
        parentId: asInt(json['parent_id']),
        status: asInt(json['status']) ?? 1,
        position: asInt(json['position']) ?? 0,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        if (image != null) 'image': image,
        if (parentId != null) 'parent_id': parentId,
        'status': status,
        'position': position,
      };
}
