class ServiceEntity {
  final String id;
  final String name;
  final String? description;
  final String? imagePath;

  const ServiceEntity({
    required this.id,
    required this.name,
    this.description,
    this.imagePath,
  });
}
