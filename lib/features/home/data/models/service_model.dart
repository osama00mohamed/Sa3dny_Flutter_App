import 'package:sa3dny/features/home/domain/entities/service_entity.dart';

class ServiceModel extends ServiceEntity {
  const ServiceModel({
    required super.id,
    required super.name,
    super.description,
    super.imagePath,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id:          json['id']?.toString() ?? '',
      name:        json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      imagePath:   json['imagePath']?.toString(),
    );
  }
}
