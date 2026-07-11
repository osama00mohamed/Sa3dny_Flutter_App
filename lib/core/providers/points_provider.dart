import 'package:flutter/material.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';


class PointsProvider extends ChangeNotifier {
  int _points = 0;
  bool _isLoading = false;

  int  get points    => _points;
  bool get isLoading => _isLoading;


  Future<void> fetchPoints() async {
    final customerId = await TokenStorage.getUserId();
    if (customerId == null || customerId.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final response =
          await DioClient.dio.get(ApiConstants.getPoints(customerId));
      _points = (response.data['points'] as num?)?.toInt() ?? 0;
    } catch (_) {

    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  void addPoints(int amount) {
    _points += amount;
    notifyListeners();
  }
}
