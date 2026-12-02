import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:construction_app/core/widgets/mandatory_upgrade_alert.dart';

void main() {
  test('MandatoryUpgradeAlert enforces non-dismissible mandatory update settings', () {
    final navKey = GlobalKey<NavigatorState>();
    final upgrader = createMandatoryUpgrader();

    final alert = MandatoryUpgradeAlert(
      upgrader: upgrader,
      navigatorKey: navKey,
      child: const SizedBox.shrink(),
    );

    expect(alert.barrierDismissible, isFalse);
    expect(alert.showIgnore, isFalse);
    expect(alert.showLater, isFalse);
    expect(alert.shouldPopScope, isNotNull);
    expect(alert.shouldPopScope!(), isFalse);
    expect(upgrader.state.durationUntilAlertAgain, Duration.zero);
  });
}
