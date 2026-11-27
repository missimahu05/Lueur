import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/momentum_models.dart';

class WidgetBridgeService {
  static const MethodChannel _channel = MethodChannel('com.lueur.app/widgets');

  Future<bool> syncAllWidgets(Map<String, dynamic> payload) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'syncWidgets',
        jsonEncode(payload),
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } catch (e) {
      debugPrint('WidgetBridge sync error: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> pullWidgetMutations() async {
    try {
      final raw = await _channel.invokeMethod<String>('pullMutations');
      if (raw == null || raw.isEmpty) return null;
      return jsonDecode(raw) as Map<String, dynamic>;
    } on MissingPluginException {
      return null;
    } catch (e) {
      debugPrint('WidgetBridge pullMutations error: $e');
      return null;
    }
  }

  Future<bool> isPinSupported() async {
    try {
      final result = await _channel.invokeMethod<bool>('isPinSupported');
      return result ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestPinWidget(HomeWidgetType type) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'requestPinWidget',
        {'widgetType': type.androidProviderKey},
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } catch (e) {
      debugPrint('WidgetBridge requestPinWidget error: $e');
      return false;
    }
  }
}
