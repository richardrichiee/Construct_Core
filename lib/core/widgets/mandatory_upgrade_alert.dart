import 'package:flutter/material.dart';
import 'package:upgrader/upgrader.dart';

/// Creates an [Upgrader] configured to check Google Play Store / Apple App Store
/// on every launch without suppressing subsequent prompts.
Upgrader createMandatoryUpgrader() {
  return Upgrader(
    durationUntilAlertAgain: Duration.zero,
  );
}

/// Mandatory store update dialog that hides Ignore/Later actions, blocks
/// barrier/back dismissal, and keeps the dialog open after redirecting to the
/// Play Store or App Store so the user cannot bypass a required update.
class MandatoryUpgradeAlert extends UpgradeAlert {
  MandatoryUpgradeAlert({
    super.key,
    required Upgrader super.upgrader,
    required GlobalKey<NavigatorState> super.navigatorKey,
    super.child,
  }) : super(
          barrierDismissible: false,
          showIgnore: false,
          showLater: false,
          shouldPopScope: _neverPop,
        );

  static bool _neverPop() => false;

  @override
  UpgradeAlertState createState() => _MandatoryUpgradeAlertState();
}

class _MandatoryUpgradeAlertState extends UpgradeAlertState {
  @override
  void onUserUpdated(BuildContext context, bool shouldPop) {
    // Pass shouldPop = false so returning from the store does not dismiss
    // the mandatory update gate.
    super.onUserUpdated(context, false);
  }
}
