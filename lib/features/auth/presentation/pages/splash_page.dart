import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/server_health_service.dart';
import '../../../../core/storage/local_storage_service.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  String? _connectionError;
  bool _isRetrying = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();

    _checkAuthSession();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<String> _determineInitialRoute() async {
    try {
      await LocalStorageService.getBaseUrl();
      final isLoggedIn = await LocalStorageService.isLoggedIn();
      final user = await LocalStorageService.getUser();

      if (isLoggedIn || user != null) {
        if (user != null && user.userId <= 0) {
          await LocalStorageService.clearUserSession();
          return '/login';
        }
        final expiredForNewDay =
            await LocalStorageService.isSessionExpiredForNewDay();
        if (expiredForNewDay) {
          await LocalStorageService.invalidateSessionForNewDay();
          return '/login?reason=daily_reauth';
        }
        if (user != null && user.isPunchNeeded) {
          final isVerified = await LocalStorageService.isBiometricVerified();
          if (!isVerified) {
            return '/biometric-verify';
          }
        }
        return '/dashboard';
      }

      final accessPoint = await LocalStorageService.getAccessPoint();
      if (accessPoint != null && accessPoint.isNotEmpty) {
        return '/login';
      }
    } catch (_) {}

    return '/company-access';
  }

  Future<void> _checkAuthSession({bool skipSplashDelay = false}) async {
    if (skipSplashDelay && mounted) {
      setState(() => _isRetrying = true);
    }

    // Displays splash screen for at least 2.5 seconds on initial launch
    final minSplashDelay = skipSplashDelay
        ? Future<void>.value()
        : Future.delayed(const Duration(milliseconds: 2500));

    final targetRoute = await _determineInitialRoute();
    final needsLiveServer =
        targetRoute == '/dashboard' || targetRoute == '/biometric-verify';

    ServerHealthResult? health;
    if (needsLiveServer) {
      health = await ServerHealthService.checkServerReachable();
    }
    await minSplashDelay;

    if (!mounted) return;

    if (needsLiveServer && health != null && !health.isReachable) {
      setState(() {
        _isRetrying = false;
        _connectionError = health!.message;
      });
      return;
    }

    context.go(targetRoute);
  }

  Future<void> _signOutFromError() async {
    await LocalStorageService.clearUserSession();
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Centered Construction App Logo or Server/Connection Error View
          Center(
            child: _connectionError != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFFECACA),
                            ),
                          ),
                          child: const Icon(
                            Icons.cloud_off_rounded,
                            size: 40,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Unable to Connect',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _connectionError!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            height: 1.45,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isRetrying
                                ? null
                                : () => _checkAuthSession(skipSplashDelay: true),
                            icon: _isRetrying
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded, size: 20),
                            label: Text(
                              _isRetrying ? 'Checking...' : 'Retry',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E3A8A),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: _isRetrying ? null : _signOutFromError,
                          child: Text(
                            'Sign Out',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : FadeTransition(
              opacity: _fadeAnimation,
              child: Image.asset(
                'assets/images/construction_logo.png',
                width: 200,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Text(
                  AppConstants.appName,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E3A8A),
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
          ),

          // 2. Bottom "Powered by Cryptone" Footer
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 28,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Powered by',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF94A3B8),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Image.asset(
                    'assets/images/cryptone_logo.png',
                    height: 20,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Text(
                      'Cryptone',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
