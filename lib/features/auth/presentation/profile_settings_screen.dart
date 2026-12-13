import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../data/auth_storage.dart';
import '../domain/user.dart';
import '../providers.dart';

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProfileSettingsScreen> createState() =>
      _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends ConsumerState<ProfileSettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  AuthUser? _user;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasChanges = false;
  File? _selectedImage;
  String? _base64Image;
  bool _isPickingImage = false;
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _nameController.addListener(_checkForChanges);
    _surnameController.addListener(_checkForChanges);
    _usernameController.addListener(_checkForChanges);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      // Önce cache'den kontrol et
      final cachedUser = await AuthStorage.getUserData();
      if (cachedUser != null) {
        if (mounted) {
          setState(() {
            _user = cachedUser;
            _nameController.text = cachedUser.name;
            _surnameController.text = cachedUser.surname;
            _emailController.text = cachedUser.email;
            _usernameController.text = cachedUser.username ?? '';
            _selectedGender = cachedUser.gender;
            _isLoading = false;
            _hasChanges = false; // Başlangıçta değişiklik yok
          });
          // Veri yüklendikten sonra değişiklik kontrolü yap
          _checkForChanges();
        }
        return;
      }

      // Cache'de yoksa API'den çek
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
                _nameController.text = user.name;
                _surnameController.text = user.surname;
                _emailController.text = user.email;
                _usernameController.text = user.username ?? '';
                _selectedGender = user.gender;
                _isLoading = false;
                _hasChanges = false; // Başlangıçta değişiklik yok
              });
              // Veri yüklendikten sonra değişiklik kontrolü yap
              _checkForChanges();
            }
          }
        }
      }
    } catch (e) {
      debugPrint(
        'ProfileSettingsScreen: Kullanıcı bilgileri yüklenirken hata - $e',
      );
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _checkForChanges() {
    if (_user == null || !mounted) return;

    final nameChanged = _nameController.text.trim() != _user!.name;
    final surnameChanged = _surnameController.text.trim() != _user!.surname;
    final usernameChanged =
        _usernameController.text.trim() != (_user!.username ?? '');
    final photoChanged = _selectedImage != null || _base64Image != null;
    final genderChanged = _selectedGender != _user!.gender;

    if (mounted) {
      setState(() {
        _hasChanges =
            nameChanged ||
            surnameChanged ||
            usernameChanged ||
            photoChanged ||
            genderChanged;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isPickingImage) return;

    try {
      setState(() => _isPickingImage = true);
      final picker = ImagePicker();
      final image = await picker.pickImage(source: source);

      if (image != null) {
        final file = File(image.path);
        final bytes = await file.readAsBytes();
        final base64String = base64Encode(bytes);
        _base64Image = 'data:image/jpeg;base64,$base64String';

        setState(() {
          _selectedImage = file;
          _isPickingImage = false;
        });
        _checkForChanges();
      } else {
        setState(() => _isPickingImage = false);
      }
    } catch (e) {
      debugPrint('ProfileSettingsScreen: Resim seçme hatası - $e');
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A2E43),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3ACCE1).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.add_a_photo_rounded,
                    color: Color(0xFF3ACCE1),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fotoğraf Seç',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Profil fotoğrafını nasıl eklemek istersin?',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildModalOption(
              icon: Icons.photo_library_rounded,
              title: 'Galeriden Seç',
              subtitle: 'Kayıtlı fotoğraflarından birini seç',
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 16),
            _buildModalOption(
              icon: Icons.camera_alt_rounded,
              title: 'Kamera ile Çek',
              subtitle: 'Yeni bir fotoğraf çek',
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            if (_selectedImage != null ||
                (_user?.photo?.isNotEmpty ?? false)) ...[
              const SizedBox(height: 16),
              _buildDeleteModalOption(
                icon: Icons.delete_rounded,
                title: 'Fotoğrafı Kaldır',
                subtitle: 'Seçili fotoğrafı kaldır',
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedImage = null;
                    _base64Image = '';
                  });
                  _checkForChanges();
                },
              ),
            ],
            SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  Widget _buildModalOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2E43),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF667eea), const Color(0xFF764ba2)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeleteModalOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2E43),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withOpacity(0.3), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.red, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (_user == null || !_hasChanges) return;

    setState(() => _isSaving = true);

    try {
      final authService = ref.read(authServiceProvider);

      final response = await authService.updateUser(
        id: _user!.id,
        name: _nameController.text.trim(),
        surname: _surnameController.text.trim(),
        email: _emailController.text.trim(),
        username: _usernameController.text.trim().isEmpty
            ? null
            : _usernameController.text.trim(),
        photo: _base64Image,
        gender: _selectedGender,
      );

      bool isSuccess(dynamic v) {
        if (v is bool) return v;
        if (v is num) return v != 0;
        if (v is String) {
          final s = v.toLowerCase();
          return s == 'true' || s == '1';
        }
        return false;
      }

      final success = isSuccess(response['success']);

      if (success && mounted) {
        // Güncellenmiş kullanıcı bilgilerini al
        final updatedResponse = await authService.getUserById(_user!.id);
        if (updatedResponse['success'] == true ||
            updatedResponse['success'] == 'true' ||
            updatedResponse['success'] == 1) {
          if (updatedResponse['user'] != null) {
            final userMap = updatedResponse['user'] as Map<String, dynamic>;
            final updatedUser = AuthUser.fromMap(userMap);
            await AuthStorage.saveUserData(updatedUser);

            if (mounted) {
              setState(() {
                _user = updatedUser;
                _hasChanges = false;
                _selectedImage = null;
                _base64Image = null;
              });

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profil başarıyla güncellendi'),
                  backgroundColor: Color(0xFF3ACCE1),
                ),
              );

              // UserDrawer'ı yenilemek için Navigator.pop ile geri dön
              Navigator.pop(context, true);
            }
          }
        }
      } else {
        if (mounted) {
          // Response'u debug için logla
          debugPrint('ProfileSettingsScreen: Update response - $response');

          final errorMessage =
              response['message']?.toString() ??
              (response['success'] == false
                  ? 'Güncelleme başarısız'
                  : 'Beklenmeyen bir hata oluştu');

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      debugPrint('ProfileSettingsScreen: Profil güncelleme hatası - $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bir hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildProfileImage() {
    if (_isLoading) {
      return Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.1),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFF3ACCE1),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: _isPickingImage ? null : _showImageSourceDialog,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.white.withOpacity(0.1),
            backgroundImage: _selectedImage != null
                ? FileImage(_selectedImage!)
                : (_user?.photo != null && _user!.photo!.isNotEmpty)
                ? NetworkImage(
                    ref
                        .read(authServiceProvider)
                        .getProfilePhotoUrl(_user!.photo!),
                  )
                : null,
            child:
                (_selectedImage == null &&
                    (_user?.photo == null || _user!.photo!.isEmpty))
                ? const Icon(Icons.person, color: Colors.white, size: 60)
                : null,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF3ACCE1),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF2A2E43), width: 3),
              ),
              child: _isPickingImage
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.camera_alt, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hintText,
    required IconData icon,
    required TextEditingController controller,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.7),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: readOnly,
          enableInteractiveSelection: !readOnly,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 16,
            ),
            prefixIcon: Icon(
              icon,
              color: readOnly
                  ? Colors.white.withOpacity(0.3)
                  : Colors.white.withOpacity(0.7),
            ),
            filled: true,
            fillColor: readOnly
                ? Colors.white.withOpacity(0.05)
                : Colors.white.withOpacity(0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: readOnly
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  )
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: Color(0xFF3ACCE1),
                      width: 1,
                    ),
                  ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF22283D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2E43),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
        title: const Text(
          'Profil Ayarları',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton(
              onPressed: (_hasChanges && !_isSaving) ? _saveProfile : null,
              child: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF3ACCE1),
                      ),
                    )
                  : Text(
                      'Kaydet',
                      style: TextStyle(
                        color: _hasChanges
                            ? const Color(0xFF3ACCE1)
                            : Colors.white.withOpacity(0.3),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF3ACCE1)),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    _buildProfileImage(),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _isPickingImage
                          ? null
                          : _showImageSourceDialog,
                      child: Text(
                        'Resmi değiştir',
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withOpacity(0.7),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildTextField(
                      label: 'Ad',
                      hintText: 'Adınızı girin',
                      icon: Icons.person_outline,
                      controller: _nameController,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Soyad',
                      hintText: 'Soyadınızı girin',
                      icon: Icons.person_outline,
                      controller: _surnameController,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'E-posta',
                      hintText: 'E-posta adresiniz',
                      icon: Icons.email_outlined,
                      controller: _emailController,
                      readOnly: true,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Kullanıcı Adı',
                      hintText: 'Kullanıcı adınızı girin',
                      icon: Icons.alternate_email,
                      controller: _usernameController,
                    ),
                    const SizedBox(height: 16),
                    _buildGenderSelection(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGenderSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CİNSİYET',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.7),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildGenderButton('Erkek', const Color(0xFF3ACCE1)),
            const SizedBox(width: 12),
            _buildGenderButton('Kadın', const Color(0xFFFFE600)),
          ],
        ),
      ],
    );
  }

  Widget _buildGenderButton(String gender, Color activeColor) {
    final isSelected = _selectedGender == gender;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedGender = gender;
          });
          _checkForChanges();
        },
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withOpacity(0.2)
                : Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? activeColor : Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              gender,
              style: TextStyle(
                color: isSelected ? activeColor : Colors.white.withOpacity(0.7),
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
