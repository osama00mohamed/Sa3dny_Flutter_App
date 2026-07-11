import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/features/home/data/models/request_model.dart';

class HomeRemoteDatasource {
  Future<List<RequestModel>> getRequests(String customerId) async {
    final res = await DioClient.dio.get(
      ApiConstants.customerRequests(customerId),
    );
    final list = res.data as List<dynamic>;
    return list.map((e) => RequestModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createRequest({
    required String customerId,
    required String serviceId,
    required String descriptionReq,
    required String address,
    required String phone,
  }) async {
    await DioClient.dio.post(
      ApiConstants.createRequest,
      data: {
        'customer_Id':     customerId,
        'service_Id':      serviceId,
        'description_Req': descriptionReq,
        'address':         address,
        'phone':           phone,
      },
    );
  }

  Future<void> approveOffer(String offerId) async {
    await DioClient.dio.post(
      ApiConstants.approveOffer,
      data: {'offerId': offerId},
    );
  }
}
