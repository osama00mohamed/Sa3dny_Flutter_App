// FILE: lib/core/providers/points_provider.dart
// ACTION: New file. Register it in main.dart alongside LocaleProvider.

import 'package:flutter/material.dart';
import 'package:sa3dny/core/utils/api_constants.dart';
import 'package:sa3dny/core/utils/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';

/// Holds the customer's current points balance and refreshes it from the API.
/// Wrap MaterialApp with MultiProvider and include this alongside LocaleProvider.
class PointsProvider extends ChangeNotifier {
  int _points = 0;
  bool _isLoading = false;

  int  get points    => _points;
  bool get isLoading => _isLoading;

  /// Call once after login and after every offer acceptance.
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
      // Keep previous value on network failure
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Optimistically add points locally (before next server sync).
  void addPoints(int amount) {
    _points += amount;
    notifyListeners();
  }
}
