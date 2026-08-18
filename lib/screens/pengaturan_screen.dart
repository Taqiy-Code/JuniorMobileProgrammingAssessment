import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';
import 'auth/login_screen.dart';

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  final AuthService _authService = AuthService();
  Pengguna? _pengguna;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final user = await _authService.getCurrentPengguna();
      if (mounted) {
        setState(() {
          _pengguna = user;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showInfoAplikasiDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(LucideIcons.info, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Informasi Aplikasi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Column(
                children: [
                  Icon(LucideIcons.heartPulse, size: 48, color: AppColors.primary),
                  SizedBox(height: 8),
                  Text(
                    'Sehat Selalu',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                  ),
                  Text(
                    'Versi 1.0.0+1',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 10),
            _buildInfoRow('Nama Platform', 'Sehat Selalu Mobile'),
            _buildInfoRow('Kategori', 'Layanan Kesehatan Digital'),
            _buildInfoRow('Wilayah Layanan', 'Sungailiat, Bangka Belitung'),
            _buildInfoRow('Framework', 'Flutter'),
            _buildInfoRow('Database', 'PostgreSQL (Supabase)'),

            const SizedBox(height: 12),
            const Text(
              'Aplikasi ini mempermudah pasien dalam mengakses layanan kesehatan puskesmas secara digital.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showInfoPengembangDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(LucideIcons.code, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Informasi Pengembang',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Pengembang', 'Taqiy Jayya Muhammad'),
            _buildInfoRow('Sertifikasi', 'Associate Mobile Programming'),
            _buildInfoRow('Github', 'https://github.com/taqiy-code'),
            const SizedBox(height: 12),
            const Text(
              'Dikembangkan dalam rangka Asesmen Sertifikasi Kompetensi Mobile Programming.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleHapusAkunPermanen() async {
    final confirm1 = await AppDialog.showConfirmation(
      context: context,
      title: 'Hapus Akun Permanen?',
      message:
          'Tindakan ini tidak dapat dibatalkan. Seluruh riwayat pendaftaran dan data akun Anda akan dihapus secara permanen dari server.',
      confirmText: 'Lanjutkan Hapus',
      cancelText: 'Batal',
    );

    if (confirm1 != true) return;

    if (!mounted) return;

    final confirm2 = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(LucideIcons.triangleAlert, color: AppColors.error, size: 24),
            SizedBox(width: 10),
            Text('Konfirmasi Akhir', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Apakah Anda benar-benar yakin ingin menghapus akun Anda secara permanen?',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Hapus Permanen'),
          ),
        ],
      ),
    );

    if (confirm2 != true) return;

    if (!mounted) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
      await _authService.deleteAccount(_pengguna?.id);
      if (!mounted) return;
      Navigator.pop(context); // close loading

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // close loading
      AppDialog.showError(
        context: context,
        title: 'Gagal Menghapus Akun',
        message: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Pengaturan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0.5,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi & Aplikasi',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  _buildSettingTile(
                    icon: LucideIcons.info,
                    iconColor: AppColors.primary,
                    bgColor: AppColors.surface,
                    title: 'Informasi Aplikasi',
                    subtitle: 'Versi, deskripsi, & modul faskes Sehat Selalu',
                    onTap: _showInfoAplikasiDialog,
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    icon: LucideIcons.code,
                    iconColor: AppColors.primary,
                    bgColor: AppColors.surface,
                    title: 'Informasi Pengembang',
                    subtitle: 'Tim dev, sertifikasi kompetensi, & kontak support',
                    onTap: _showInfoPengembangDialog,
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Manajemen Akun & Keamanan',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  _buildSettingTile(
                    icon: LucideIcons.keyRound,
                    iconColor: AppColors.primary,
                    bgColor: AppColors.surface,
                    title: 'Ubah Password',
                    subtitle: 'Perbarui kata sandi akun Anda untuk keamanan',
                    onTap: _showUbahPasswordModal,
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    icon: LucideIcons.userX,
                    iconColor: AppColors.error,
                    bgColor: AppColors.surface,
                    title: 'Hapus Permanen Akun',
                    subtitle: 'Hapus seluruh data akun & riwayat kunjungan Anda',
                    onTap: _handleHapusAkunPermanen,
                    isDanger: true,
                  ),
                ],
              ),
            ),
    );
  }

  void _showUbahPasswordModal() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isObscureOld = true;
    bool isObscureNew = true;
    bool isObscureConfirm = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Ubah Password Akun',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Masukkan password saat ini dan password baru Anda.',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: oldPasswordController,
                      obscureText: isObscureOld,
                      decoration: InputDecoration(
                        labelText: 'Password Saat Ini',
                        prefixIcon: const Icon(LucideIcons.lock, color: AppColors.primary, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                            isObscureOld ? LucideIcons.eyeOff : LucideIcons.eye,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          onPressed: () => setModalState(() => isObscureOld = !isObscureOld),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Masukkan password saat ini';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: newPasswordController,
                      obscureText: isObscureNew,
                      decoration: InputDecoration(
                        labelText: 'Password Baru',
                        prefixIcon: const Icon(LucideIcons.keyRound, color: AppColors.primary, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                            isObscureNew ? LucideIcons.eyeOff : LucideIcons.eye,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          onPressed: () => setModalState(() => isObscureNew = !isObscureNew),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Masukkan password baru';
                        }
                        if (val.length < 6) {
                          return 'Password minimal 6 karakter';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: confirmPasswordController,
                      obscureText: isObscureConfirm,
                      decoration: InputDecoration(
                        labelText: 'Konfirmasi Password Baru',
                        prefixIcon: const Icon(LucideIcons.checkCheck, color: AppColors.primary, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                            isObscureConfirm ? LucideIcons.eyeOff : LucideIcons.eye,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          onPressed: () => setModalState(() => isObscureConfirm = !isObscureConfirm),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Konfirmasi password baru Anda';
                        }
                        if (val != newPasswordController.text) {
                          return 'Konfirmasi password tidak cocok';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          Navigator.of(ctx).pop();
                          await _handleProcessUbahPassword(
                            oldPasswordController.text,
                            newPasswordController.text,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Simpan Password Baru',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleProcessUbahPassword(String oldPassword, String newPassword) async {
    if (_pengguna == null) return;
    setState(() => _isLoading = true);
    try {
      await _authService.changePassword(
        userId: _pengguna!.id,
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      await AppDialog.showSuccess(
        context: context,
        title: 'Password Diperbarui',
        message: 'Password akun Anda berhasil diubah. Gunakan password baru ini untuk login berikutnya.',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppDialog.showError(
        context: context,
        title: 'Gagal Ubah Password',
        message: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDanger ? AppColors.error.withValues(alpha: 0.3) : AppColors.border.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: isDanger ? AppColors.error : AppColors.textPrimary,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        trailing: Icon(
          LucideIcons.chevronRight,
          color: isDanger ? AppColors.error : AppColors.textMuted,
          size: 20,
        ),
      ),
    );
  }
}
