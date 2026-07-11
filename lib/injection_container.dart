import 'package:get_it/get_it.dart';
import 'package:sa3dny/features/auth/data/datasource/auth_remote_datasource.dart';
import 'package:sa3dny/features/auth/data/repo/auth_repo_impl.dart';
import 'package:sa3dny/features/auth/domain/repos/auth_repository.dart';
import 'package:sa3dny/features/auth/domain/usecases/login_usecase.dart';
import 'package:sa3dny/features/auth/domain/usecases/register_usecase.dart';
import 'package:sa3dny/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:sa3dny/features/home/data/datasource/home_remote_datasource.dart';
import 'package:sa3dny/features/home/data/repo/home_repo_impl.dart';
import 'package:sa3dny/features/home/domain/repos/home_repository.dart';
import 'package:sa3dny/features/home/domain/usecases/approve_offer_usecase.dart';
import 'package:sa3dny/features/home/domain/usecases/create_request_usecase.dart';
import 'package:sa3dny/features/home/domain/usecases/get_requests_usecase.dart';
import 'package:sa3dny/features/home/presentation/cubit/home_cubit.dart';

final sl = GetIt.instance;

void setupInjection() {
  // ── Auth ────────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDatasource>(
      () => AuthRemoteDatasource());

  sl.registerLazySingleton<AuthRepository>(
      () => AuthRepoImpl(sl()));

  sl.registerLazySingleton(() => LoginUsecase(sl()));
  sl.registerLazySingleton(() => RegisterUsecase(sl()));

  sl.registerFactory(() => AuthCubit(sl(), sl()));

  // ── Home ────────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<HomeRemoteDatasource>(
      () => HomeRemoteDatasource());

  sl.registerLazySingleton<HomeRepository>(
      () => HomeRepoImpl(sl()));

  sl.registerLazySingleton(() => GetRequestsUsecase(sl()));
  sl.registerLazySingleton(() => CreateRequestUsecase(sl()));
  sl.registerLazySingleton(() => ApproveOfferUsecase(sl()));

  sl.registerFactory(() => HomeCubit(sl(), sl(), sl()));
}
