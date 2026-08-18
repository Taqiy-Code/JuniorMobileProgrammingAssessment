import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';
import 'auth/login_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();

  Pengguna? _pengguna;
  bool _isLoading = true;
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  Future<void> _loadProfil() async {
    setState(() => _isLoading = true);
    try {
      final user = await _authService.getCurrentPengguna();
      if (mounted) {
        setState(() {
          _pengguna = user;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showError(
          context: context,
          title: 'Gagal Memuat Profil',
          message: e.toString().replaceAll('Exception: ', ''),
        );
      }
    }
  }

  Future<void> _pickAndUploadPhoto(ImageSource source) async {
    if (_pengguna == null) return;

    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (picked == null) return;

      setState(() => _isUploadingPhoto = true);

      final bytes = await picked.readAsBytes();
      final ext = picked.name.split('.').last;

      final publicUrl = await _authService.uploadFotoProfil(
        userId: _pengguna!.id.toString(),
        fileBytes: bytes,
        fileExtension: ext.isNotEmpty ? ext : 'jpg',
      );

      final updatedPengguna = _pengguna!.copyWith(fotoProfil: publicUrl);
      await _authService.updateProfile(updatedPengguna);

      if (!mounted) return;

      setState(() {
        _pengguna = updatedPengguna;
        _isUploadingPhoto = false;
      });

      await AppDialog.showSuccess(
        context: context,
        title: 'Foto Profil Diperbarui',
        message: 'Foto profil Anda berhasil diunggah dan diperbarui.',
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
        AppDialog.showError(
          context: context,
          title: 'Gagal Mengunggah Foto',
          message: e.toString().replaceAll('Exception: ', ''),
        );
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Ubah Foto Profil',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(LucideIcons.images, color: AppColors.primary),
                  title: const Text('Buka Galeri'),
                  onTap: () {
                    Navigator.of(context).pop();
                    _pickAndUploadPhoto(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(LucideIcons.camera, color: AppColors.primary),
                  title: const Text('Buka Kamera'),
                  onTap: () {
                    Navigator.of(context).pop();
                    _pickAndUploadPhoto(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleLogout() async {
    final confirm = await AppDialog.showConfirmation(
      context: context,
      title: 'Konfirmasi Keluar',
      message: 'Apakah Anda yakin ingin keluar dari akun Anda?',
      confirmText: 'Keluar',
      cancelText: 'Batal',
    );

    if (confirm != true) return;

    await _authService.signOut();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  String _formatJoinDate(DateTime? date) {
    if (date == null) return 'Baru Bergabung';
    try {
      return '${date.day} ${_getNamaBulan(date.month)} ${date.year}';
    } catch (_) {
      return 'Baru Bergabung';
    }
  }

  String _getNamaBulan(int month) {
    const bulan = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    if (month >= 1 && month <= 12) return bulan[month - 1];
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Profil Pengguna',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.primaryLight,
                          backgroundImage: _pengguna?.fotoProfil != null && _pengguna!.fotoProfil!.isNotEmpty
                              ? NetworkImage(_pengguna!.fotoProfil!)
                              : null,
                          child: _pengguna?.fotoProfil == null || _pengguna!.fotoProfil!.isEmpty
                              ? const Icon(LucideIcons.user, color: AppColors.primary, size: 48)
                              : null,
                        ),
                        if (_isUploadingPhoto)
                          Positioned.fill(
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black38,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _showImagePickerOptions,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2.5),
                              ),
                              child: const Icon(
                                LucideIcons.camera,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _pengguna?.namaPengguna ?? 'Pengguna',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _pengguna?.email ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSingleInfoCard(
                    icon: LucideIcons.idCard,
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.surface,
                    title: 'Nama Lengkap',
                    value: _pengguna?.namaPengguna ?? '-',
                  ),
                  const SizedBox(height: 12),
                  _buildSingleInfoCard(
                    icon: LucideIcons.mail,
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.surface,
                    title: 'Email',
                    value: _pengguna?.email ?? '-',
                  ),
                  const SizedBox(height: 12),
                  _buildSingleInfoCard(
                    icon: LucideIcons.phone,
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.surface,
                    title: 'Nomor Handphone',
                    value: _pengguna?.noHp != null && _pengguna!.noHp!.isNotEmpty
                        ? _pengguna!.noHp!
                        : 'Belum ditambahkan',
                  ),
                  const SizedBox(height: 12),
                  _buildSingleInfoCard(
                    icon: LucideIcons.shieldCheck,
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.surface,
                    title: 'Peran Akun',
                    value: _pengguna?.idDokter != null ? 'Dokter Praktik' : 'Pasien',
                  ),
                  const SizedBox(height: 12),
                  _buildSingleInfoCard(
                    icon: LucideIcons.calendar,
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.surface,
                    title: 'Bergabung Sejak',
                    value: _formatJoinDate(_pengguna?.createdAt),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _handleLogout,
                      icon: const Icon(LucideIcons.logOut, color: AppColors.error, size: 18),
                      label: const Text(
                        'Keluar Akun',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSingleInfoCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  softWrap: true,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
