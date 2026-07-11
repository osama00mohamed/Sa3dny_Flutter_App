import 'package:sa3dny/features/home/domain/entities/request_entity.dart';

class RequestModel extends RequestEntity {
  const RequestModel({
    required super.id,
    required super.customerId,
    required super.serviceId,
    required super.serviceName,
    required super.descriptionReq,
    required super.address,
    required super.phone,
    required super.status,
    super.price,
    super.offerId,
  });

  factory RequestModel.fromJson(Map<String, dynamic> json) {
    return RequestModel(
      id:             json['request_Id']?.toString() ?? '',
      customerId:     json['customer_Id']?.toString() ?? '',
      serviceId:      json['service_Id']?.toString() ?? '',
      serviceName:    json['serviceName']?.toString() ?? '',
      descriptionReq: json['description_Req']?.toString() ?? '',
      address:        json['address']?.toString() ?? '',
      phone:          json['phone']?.toString() ?? '',
      status:         json['status']?.toString() ?? 'Pending',
      price:          json['price'] as num?,
      offerId:        json['offerId']?.toString(),
    );
  }
}
