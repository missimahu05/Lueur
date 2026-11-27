import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-first persistence with clean CloudSyncAdapter hook ready for Firebase.
abstract class CloudSyncAdapter {
  bool get isConnected;
  String get providerName;
  Future<void> pushSnapshot(Map<String, dynamic> data);
  Future<Map<String, dynamic>?> pullSnapshot();
}

class LocalOnlyCloudSyncAdapter implements CloudSyncAdapter {
  @override
  bool get isConnected => false;

  @override
  String get providerName => 'Stockage local (pret pour Firebase)';

  @override
  Future<void> pushSnapshot(Map<String, dynamic> data) async {}

  @override
  Future<Map<String, dynamic>?> pullSnapshot() async => null;
}

class MomentumPersistenceService {
  static const String _storageKey = 'lueur_state_v1';
  final CloudSyncAdapter cloudSync;

  MomentumPersistenceService({CloudSyncAdapter? cloudSync})
      : cloudSync = cloudSync ?? LocalOnlyCloudSyncAdapter();

  Future<Map<String, dynamic>?> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveState(Map<String, dynamic> state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(state));
    if (cloudSync.isConnected) {
      await cloudSync.pushSnapshot(state);
    }
  }
}
