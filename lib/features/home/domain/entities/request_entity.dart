class RequestEntity {
  final String id;
  final String customerId;
  final String serviceId;
  final String serviceName;
  final String descriptionReq;
  final String address;
  final String phone;
  final String status;
  final num? price;
  final String? offerId;

  const RequestEntity({
    required this.id,
    required this.customerId,
    required this.serviceId,
    required this.serviceName,
    required this.descriptionReq,
    required this.address,
    required this.phone,
    required this.status,
    this.price,
    this.offerId,
  });
}
