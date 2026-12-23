import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'enums.dart';

class SuperTooltipController extends ChangeNotifier {
  Completer<void>? _completer;
  bool _pendingVisibility = false;
  bool _isVisible = false;
  bool get isVisible => _isVisible;

  late Event event;

  Future<void> showTooltip() => _request(Event.show, visible: true);

  Future<void> hideTooltip() => _request(Event.hide, visible: false);

  Future<void> _request(Event newEvent, {required bool visible}) {
    // Release anyone still awaiting a request that has been superseded.
    final previous = _completer;
    if (previous != null && !previous.isCompleted) {
      previous.complete();
    }

    event = newEvent;
    _pendingVisibility = visible;
    final completer = Completer<void>();
    _completer = completer;
    notifyListeners();
    return completer.future;
  }

  /// Marks the pending show/hide request as finished and updates [isVisible].
  void complete() {
    final completer = _completer;
    if (completer != null && !completer.isCompleted) {
      _isVisible = _pendingVisibility;
      completer.complete();
    }
  }

  /// Finishes the pending request without changing [isVisible].
  ///
  /// Used by `SuperTooltip` when a tooltip could not be presented.
  void cancel() {
    final completer = _completer;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }
}
