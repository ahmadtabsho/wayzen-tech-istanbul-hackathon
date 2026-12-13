import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/data/auth_storage.dart';
import '../../../auth/domain/user.dart';
import '../../../auth/providers.dart';
import '../../../auth/presentation/login_screen.dart';
import '../../../auth/presentation/profile_settings_screen.dart';

class UserDrawer extends ConsumerStatefulWidget {
  const UserDrawer({super.key});

  @override
  ConsumerState<UserDrawer> createState() => _UserDrawerState();
}

class _UserDrawerState extends ConsumerState<UserDrawer> {
  AuthUser? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    // Önce cache'den kontrol et
    final cachedUser = await AuthStorage.getUserData();
    if (cachedUser != null) {
      setState(() {
        _user = cachedUser;
        _isLoading = false;
      });
      return;
    }

    // Cache'de yoksa API'den çek
    try {
      final userId = await AuthStorage.getUserId();
      if (userId != null && userId.isNotEmpty) {
        final authService = ref.read(authServiceProvider);
        final response = await authService.getUserById(userId);

        if (response['success'] == true ||
            response['success'] == 'true' ||
            response['success'] == 1) {
          if (response['user'] != null) {
            final userMap = response['user'] as Map<String, dynamic>;
            final user = AuthUser.fromMap(userMap);
            await AuthStorage.saveUserData(user);

            if (mounted) {
              setState(() {
                _user = user;
                _isLoading = false;
              });
              return;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('UserDrawer: Kullanıcı bilgileri yüklenirken hata - $e');
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 280,
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Stack(
        children: [
          // Üst tamamen saydam alan
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 100.0,
            child: IgnorePointer(child: Container(color: Colors.transparent)),
          ),
          // Ana içerik container'ı
          Positioned(
            top: 100.0,
            left: 0,
            right: 0,
            bottom: 90.0,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(24.0),
                bottomRight: Radius.circular(24.0),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2E43),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(5, 0),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // --- PROFİL ARKA PLAN GÖRSELİ (En alt katman, üst kısma) ---
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      // Profil bölümünün yüksekliği - biraz daha genişletildi
                      height: 195.0,
                      child: Container(
                        decoration: BoxDecoration(
                          // Soluk koyu orman temalı background
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF1a2e1a).withOpacity(0.5),
                              const Color(0xFF0d1a0d).withOpacity(0.7),
                              const Color(0xFF1a2e1a).withOpacity(0.5),
                            ],
                          ),
                        ),
                        child: Stack(
                          children: [
                            // Arka plan görseli
                            Positioned.fill(
                              child: ColorFiltered(
                                colorFilter: ColorFilter.mode(
                                  Colors.black.withOpacity(0.4),
                                  BlendMode.darken,
                                ),
                                child: Opacity(
                                  opacity: 0.5,
                                  child: Image.asset(
                                    'assets/mask.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            // Koyu overlay
                            Positioned.fill(
                              child: Container(
                                color: Colors.black.withOpacity(0.15),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // --- İÇERİK (SafeArea içinde) ---
                    SafeArea(
                      child: Transform.translate(
                        offset: const Offset(0, -20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // --- PROFİL BÖLÜMÜ (Arka plan görselinin üzerine) ---
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                20.0,
                                0.0,
                                20.0,
                                16.0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Profil Fotoğrafı
                                  _buildProfileImage(),
                                  const SizedBox(height: 16),
                                  // Ad Soyad - İkonlarla tam hizalı
                                  _buildUserName(),
                                  const SizedBox(height: 4),
                                  // Kullanıcı Adı
                                  _buildUserUsername(),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // --- MENÜ ÖĞELERİ ---
                            Expanded(
                              child: ListView(
                                padding: EdgeInsets.zero,
                                children: [
                                  _DrawerMenuItem(
                                    icon: Icons.home_outlined,
                                    label: 'Ana Sayfa',
                                    onTap: () => Navigator.pop(context),
                                  ),
                                  _DrawerMenuItem(
                                    icon: Icons.person_outline,
                                    label: 'Profil Ayarları',
                                    onTap: () async {
                                      Navigator.pop(context);
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const ProfileSettingsScreen(),
                                        ),
                                      );
                                      // Profil güncellendiyse drawer'ı yenile
                                      if (result == true && mounted) {
                                        _loadUserData();
                                      }
                                    },
                                  ),
                                  _DrawerMenuItem(
                                    icon: Icons.payment_outlined,
                                    label: 'Ödeme Yöntemleri',
                                    onTap: () => Navigator.pop(context),
                                  ),
                                  _DrawerMenuItem(
                                    icon: Icons.directions_car_outlined,
                                    label: 'Araçlarım',
                                    onTap: () => Navigator.pop(context),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 20),
                                  ),
                                  _DrawerMenuItemWithoutIcon(
                                    label: 'Hakkımızda',
                                    onTap: () => Navigator.pop(context),
                                  ),
                                  _DrawerMenuItemWithoutIcon(
                                    label: 'Gizlilik Politikası',
                                    onTap: () => Navigator.pop(context),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // --- ÇIKIŞ BUTONU (En alt) ---
                    Positioned(
                      bottom: 26,
                      left: 0,
                      right: 0,
                      child: _DrawerMenuItemWithoutIcon(
                        label: 'Çıkış',
                        isLogout: false,
                        onTap: () async {
                          // Cache'i temizle
                          await AuthStorage.clearCache();

                          // Drawer'ı kapat
                          if (context.mounted) {
                            Navigator.pop(context);
                          }

                          // Login ekranına yönlendir
                          if (context.mounted) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                              (route) => false,
                            );
                          }
                        },
                      ),
                    ),
                    // --- KAPATMA BUTONU (Sağ üst köşe, profil arka plan görselinin üzerinde) ---
                    Positioned(
                      top: 12.0,
                      right: 12.0,
                      child: IconButton(
                        icon: _buildDragHandleIcon(),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Alt tamamen saydam alan
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 90.0,
            child: IgnorePointer(child: Container(color: Colors.transparent)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileImage() {
    if (_isLoading) {
      return Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.white.withOpacity(0.1),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white54,
          ),
        ),
      );
    }

    final photoUrl = _user?.photo;
    if (photoUrl != null && photoUrl.isNotEmpty) {
      // Photo path'ini tam URL'ye çevir
      final authService = ref.read(authServiceProvider);
      final fullPhotoUrl = authService.getProfilePhotoUrl(photoUrl);

      return Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.white.withOpacity(0.1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.network(
            fullPhotoUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.person, color: Colors.white, size: 40);
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white54,
                ),
              );
            },
          ),
        ),
      );
    }

    return Container(
      width: 65,
      height: 65,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.white.withOpacity(0.1),
      ),
      child: const Icon(Icons.person, color: Colors.white, size: 40),
    );
  }

  Widget _buildUserName() {
    if (_isLoading) {
      return Container(
        height: 24,
        width: 150,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
        ),
      );
    }

    final fullName = _user?.fullName ?? 'Kullanıcı';
    return Text(
      fullName,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildUserUsername() {
    if (_isLoading) {
      return Container(
        height: 18,
        width: 120,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(4),
        ),
      );
    }

    final username = _user?.displayUsername ?? '';
    final displayText = username.startsWith('@') ? username : '@$username';
    return Text(
      displayText,
      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14),
    );
  }

  Widget _buildDragHandleIcon() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 2,
          decoration: BoxDecoration(
            color: Colors.white54,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 16,
          height: 2,
          decoration: BoxDecoration(
            color: Colors.white54,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 20,
          height: 2,
          decoration: BoxDecoration(
            color: Colors.white54,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ],
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
      ),
      onTap: onTap,
      // İkonun başlangıç noktasını profil metinleriyle eşitlemek için 20px padding
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      minLeadingWidth: 30, // İkon ve metin arasındaki boşluğu optimize eder
      visualDensity: const VisualDensity(vertical: -2), // Daha sıkı bir görünüm
    );
  }
}

class _DrawerMenuItemWithoutIcon extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLogout;

  const _DrawerMenuItemWithoutIcon({
    required this.label,
    required this.onTap,
    this.isLogout = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          color: Colors.white.withOpacity(0.5),
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      visualDensity: const VisualDensity(
        vertical: -2,
      ), // Diğer menü öğeleriyle aynı boşluk
    );
  }
}
