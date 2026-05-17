import 'package:flutter/services.dart';

class AndroidTouchBlocker {
  static const MethodChannel _channel = MethodChannel('touch_blocker');

  static Future<void> block() async {
    await _channel.invokeMethod('blockTouches');
  }

  static Future<void> unblock() async {
    await _channel.invokeMethod('unblockTouches');
  }
}
