import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_learning_data.dart';

abstract final class UserLearningDataStorage {
  static String keyFor(String userId) => 'wordiva_user_learning_data_$userId';

  static Future<UserLearningData> load(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(keyFor(userId));
    if (raw == null) return const UserLearningData();
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Saved learning data must be an object');
    }
    return UserLearningData.fromJson(decoded);
  }

  static Future<void> save(String userId, UserLearningData data) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(
      keyFor(userId),
      jsonEncode(data.toJson()),
    )) {
      throw StateError('Local storage declined the learning data update.');
    }
  }
}
