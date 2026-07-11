import 'package:flutter/foundation.dart';
import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/home/domain/usecases/approve_offer_usecase.dart';
import 'package:sa3dny/features/home/domain/usecases/create_request_usecase.dart';
import 'package:sa3dny/features/home/domain/usecases/get_requests_usecase.dart';
import 'package:sa3dny/features/home/presentation/cubit/home_state.dart';

class HomeCubit extends ChangeNotifier {
  final GetRequestsUsecase    _getRequests;
  final CreateRequestUsecase  _createRequest;
  final ApproveOfferUsecase   _approveOffer;

  HomeCubit(this._getRequests, this._createRequest, this._approveOffer);

  HomeState _state = const HomeInitial();
  HomeState get state => _state;

  void _emit(HomeState s) {
    _state = s;
    notifyListeners();
  }

  Future<void> fetchRequests(String customerId) async {
    _emit(const HomeLoading());
    final result = await _getRequests(customerId);
    switch (result) {
      case Success(:final data):
        _emit(HomeRequestsLoaded(data));
      case Failure(:final message):
        _emit(HomeFailure(message));
    }
  }

  Future<void> createRequest({
    required String customerId,
    required String serviceId,
    required String descriptionReq,
    required String address,
    required String phone,
  }) async {
    _emit(const HomeLoading());
    final result = await _createRequest(
      customerId:     customerId,
      serviceId:      serviceId,
      descriptionReq: descriptionReq,
      address:        address,
      phone:          phone,
    );
    switch (result) {
      case Success():
        _emit(const HomeActionSuccess('Request sent successfully!'));
      case Failure(:final message):
        _emit(HomeFailure(message));
    }
  }

  Future<void> acceptOffer(String offerId, String customerId) async {
    final result = await _approveOffer(offerId);
    switch (result) {
      case Success():
        await fetchRequests(customerId);
      case Failure(:final message):
        _emit(HomeFailure(message));
    }
  }
}
