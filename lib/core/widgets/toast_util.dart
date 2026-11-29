import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart' show Alignment;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

class ToastUtil {
  static DateTime? _lastShowTime;

  static String? _lastMsg;

  /// [alignment] 默认在底部，会被鸿蒙的悬浮胶囊底栏压住；
  /// 需要保证可见的提示（如「正在检查更新」）传 topCenter。
  static void show(String? msg, {Alignment? alignment}) {
    if (msg == null || msg.isEmpty) return;
    final now = DateTime.now();
    if (msg == _lastMsg &&
        _lastShowTime != null &&
        now.difference(_lastShowTime!) < const Duration(milliseconds: 3000)) {
      return;
    }
    _lastShowTime = now;
    _lastMsg = msg;
    try {
      unawaited(
        SmartDialog.showToast(msg, alignment: alignment).catchError((Object error, StackTrace stackTrace) {
          developer.log('Toast skipped because no dialog host is active', error: error, stackTrace: stackTrace);
        }),
      );
    } catch (error, stackTrace) {
      // Async playback/network callbacks can finish while the root overlay is
      // being replaced or already disposed. A missing toast host must never
      // turn a handled stream failure into an uncaught UI exception.
      developer.log('Toast skipped because no dialog host is active', error: error, stackTrace: stackTrace);
    }
  }
}
