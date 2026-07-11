import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/home/domain/repos/home_repository.dart';

class CreateRequestUsecase {
  final HomeRepository _repo;
  const CreateRequestUsecase(this._repo);

  Future<ApiResult<void>> call({
    required String customerId,
    required String serviceId,
    required String descriptionReq,
    required String address,
    required String phone,
  }) =>
      _repo.createRequest(
        customerId:     customerId,
        serviceId:      serviceId,
        descriptionReq: descriptionReq,
        address:        address,
        phone:          phone,
      );
}
