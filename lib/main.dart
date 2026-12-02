import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app/routes/app_router.dart';
import 'app/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/storage/local_storage_service.dart';
import 'core/widgets/mandatory_upgrade_alert.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await LocalStorageService.init();
  runApp(const ConstructionApp());
}

class ConstructionApp extends StatefulWidget {
  const ConstructionApp({super.key});

  @override
  State<ConstructionApp> createState() => _ConstructionAppState();
}

class _ConstructionAppState extends State<ConstructionApp> {
  final _upgrader = createMandatoryUpgrader();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
      builder: (context, child) {
        return MandatoryUpgradeAlert(
          upgrader: _upgrader,
          navigatorKey: appRouter.routerDelegate.navigatorKey,
          child: child,
        );
      },
    );
  }
}
