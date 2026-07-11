import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/home/domain/entities/request_entity.dart';

abstract interface class HomeRepository {
  Future<ApiResult<List<RequestEntity>>> getRequests(String customerId);

  Future<ApiResult<void>> createRequest({
    required String customerId,
    required String serviceId,
    required String descriptionReq,
    required String address,
    required String phone,
  });

  Future<ApiResult<void>> approveOffer(String offerId);
}
