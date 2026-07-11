import 'package:dio/dio.dart';
import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/home/data/datasource/home_remote_datasource.dart';
import 'package:sa3dny/features/home/domain/entities/request_entity.dart';
import 'package:sa3dny/features/home/domain/repos/home_repository.dart';

class HomeRepoImpl implements HomeRepository {
  final HomeRemoteDatasource _datasource;
  const HomeRepoImpl(this._datasource);

  @override
  Future<ApiResult<List<RequestEntity>>> getRequests(String customerId) async {
    try {
      final list = await _datasource.getRequests(customerId);
      return Success(list);
    } on DioException catch (e) {
      return Failure(
        e.response?.data?['message']?.toString() ?? 'Failed to load requests.',
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return const Failure('Unexpected error loading requests.');
    }
  }

  @override
  Future<ApiResult<void>> createRequest({
    required String customerId,
    required String serviceId,
    required String descriptionReq,
    required String address,
    required String phone,
  }) async {
    try {
      await _datasource.createRequest(
        customerId:     customerId,
        serviceId:      serviceId,
        descriptionReq: descriptionReq,
        address:        address,
        phone:          phone,
      );
      return const Success(null);
    } on DioException catch (e) {
      return Failure(
        e.response?.data?['message']?.toString() ?? 'Request failed.',
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return const Failure('Unexpected error creating request.');
    }
  }

  @override
  Future<ApiResult<void>> approveOffer(String offerId) async {
    try {
      await _datasource.approveOffer(offerId);
      return const Success(null);
    } on DioException catch (e) {
      return Failure(
        e.response?.data?['message']?.toString() ?? 'Failed to approve offer.',
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return const Failure('Unexpected error approving offer.');
    }
  }
}
