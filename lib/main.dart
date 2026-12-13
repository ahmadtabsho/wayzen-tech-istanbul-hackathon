import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_storage.dart';
import 'features/auth/domain/user.dart';
import 'features/auth/providers.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'features/notifications/presentation/notification_screens.dart';
import 'features/onboarding/presentation/onboarding_wrapper.dart';
import 'features/onboarding/data/onboarding_storage.dart';

void main() {
  runApp(const ProviderScope(child: ParkingApp()));
}

class ParkingApp extends StatelessWidget {
  const ParkingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wayzen',
      theme: AppTheme.darkTheme(),
      home: const AuthWrapper(),
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/notification1': (context) => const NotificationScreen1(),
        '/notification2': (context) => const NotificationScreen2(),
        '/notification3': (context) => const NotificationScreen3(),
      },
    );
  }
}

/// Uygulama başlangıcında cache kontrolü yapan wrapper widget
class AuthWrapper extends ConsumerStatefulWidget {
  const AuthWrapper({super.key});

  @override
  ConsumerState<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends ConsumerState<AuthWrapper> {
  bool _isLoading = true;
  bool _isAuthenticated = false;
  bool _onboardingCompleted = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      // Check if onboarding has been completed
      _onboardingCompleted = await OnboardingStorage.hasCompletedOnboarding();

      // Cache'de user ID var mı kontrol et
      final hasCachedUserId = await AuthStorage.hasCachedUserId();

      if (hasCachedUserId) {
        // User ID varsa, API'den kullanıcı bilgilerini çek
        final userId = await AuthStorage.getUserId();
        if (userId != null && userId.isNotEmpty && mounted) {
          try {
            final authService = ref.read(authServiceProvider);
            final response = await authService.getUserById(userId);

            // API'den başarılı yanıt geldiyse otomatik login
            final success = response['success'];
            if (success == true || success == 'true' || success == 1) {
              // Kullanıcı bilgilerini cache'e kaydet
              if (response['user'] != null) {
                final userMap = response['user'] as Map<String, dynamic>;
                final user = AuthUser.fromMap(userMap);
                await AuthStorage.saveUserData(user);
              }

              if (mounted) {
                setState(() {
                  _isAuthenticated = true;
                  _isLoading = false;
                });
                return;
              }
            }
          } catch (e) {
            // API hatası - cache'i temizle ve login'e yönlendir
            debugPrint('AuthWrapper: API hatası - $e');
            await AuthStorage.clearCache();
          }
        }
      }

      // Cache yoksa veya API başarısızsa login ekranına yönlendir
      if (mounted) {
        setState(() {
          _isAuthenticated = false;
          _isLoading = false;
        });
      }
    } catch (e) {
      // Hata durumunda güvenli tarafta kal - LoginScreen'e yönlendir
      debugPrint('AuthWrapper: _checkAuthStatus hatası - $e');
      if (mounted) {
        setState(() {
          _isAuthenticated = false;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SplashScreen();
    }

    // Show onboarding if not completed
    if (!_onboardingCompleted) {
      return OnboardingWrapper(
        nextScreen: _isAuthenticated ? const HomeScreen() : const LoginScreen(),
      );
    }

    return _isAuthenticated ? const HomeScreen() : const LoginScreen();
  }
}
