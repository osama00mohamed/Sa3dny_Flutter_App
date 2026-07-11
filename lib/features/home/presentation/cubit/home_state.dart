import 'package:sa3dny/features/home/domain/entities/request_entity.dart';

sealed class HomeState {
  const HomeState();
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeRequestsLoaded extends HomeState {
  final List<RequestEntity> requests;
  const HomeRequestsLoaded(this.requests);
}

final class HomeFailure extends HomeState {
  final String message;
  const HomeFailure(this.message);
}

final class HomeActionSuccess extends HomeState {
  final String message;
  const HomeActionSuccess(this.message);
}
