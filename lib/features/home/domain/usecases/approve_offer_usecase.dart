import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/home/domain/repos/home_repository.dart';

class ApproveOfferUsecase {
  final HomeRepository _repo;
  const ApproveOfferUsecase(this._repo);

  Future<ApiResult<void>> call(String offerId) => _repo.approveOffer(offerId);
}
