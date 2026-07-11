import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/home/domain/entities/request_entity.dart';
import 'package:sa3dny/features/home/domain/repos/home_repository.dart';

class GetRequestsUsecase {
  final HomeRepository _repo;
  const GetRequestsUsecase(this._repo);

  Future<ApiResult<List<RequestEntity>>> call(String customerId) =>
      _repo.getRequests(customerId);
}
