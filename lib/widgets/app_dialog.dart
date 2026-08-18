import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/models.dart';
import '../utils/constants.dart';

enum DialogType { success, error, info, warning }

class AppDialog extends StatelessWidget {
  final DialogType type;
  final String title;
  final String message;
  final String confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const AppDialog({
    super.key,
    required this.type,
    required this.title,
    required this.message,
    this.confirmText = 'OK',
    this.cancelText,
    this.onConfirm,
    this.onCancel,
  });

  static Future<void> showDataPasien({
    required BuildContext context,
    required Pengguna pengguna,
    RiwayatKunjungan? riwayat,
    String? rawQrCode,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => PasienDataDialog(
        pengguna: pengguna,
        riwayat: riwayat,
        rawQrCode: rawQrCode,
      ),
    );
  }

  static Future<void> showSuccess({
    required BuildContext context,
    String title = 'Berhasil',
    required String message,
    String buttonText = 'OK',
    VoidCallback? onConfirm,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AppDialog(
        type: DialogType.success,
        title: title,
        message: message,
        confirmText: buttonText,
        onConfirm: onConfirm,
      ),
    );
  }

  static Future<void> showError({
    required BuildContext context,
    String title = 'Terjadi Kesalahan',
    required String message,
    String buttonText = 'Tutup',
    VoidCallback? onConfirm,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AppDialog(
        type: DialogType.error,
        title: title,
        message: message,
        confirmText: buttonText,
        onConfirm: onConfirm,
      ),
    );
  }

  static Future<void> showInfo({
    required BuildContext context,
    required String title,
    required String message,
    String buttonText = 'Mengerti',
    VoidCallback? onConfirm,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AppDialog(
        type: DialogType.info,
        title: title,
        message: message,
        confirmText: buttonText,
        onConfirm: onConfirm,
      ),
    );
  }

  static Future<bool?> showConfirmation({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'Ya',
    String cancelText = 'Batal',
    VoidCallback? onConfirm,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AppDialog(
        type: DialogType.warning,
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: () {
          Navigator.of(ctx).pop(true);
          onConfirm?.call();
        },
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = _getDialogConfig();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.surface,
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: config.backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                config.icon,
                color: config.iconColor,
                size: 36,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (cancelText != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (onCancel != null) {
                          onCancel!();
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        cancelText!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (onConfirm != null) {
                        onConfirm!();
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      alignment: Alignment.center,
                      backgroundColor: config.buttonColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      confirmText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _DialogConfig _getDialogConfig() {
    switch (type) {
      case DialogType.success:
        return _DialogConfig(
          icon: LucideIcons.circleCheck,
          iconColor: AppColors.success,
          backgroundColor: const Color(0xFFE8F5E9),
          buttonColor: AppColors.success,
        );
      case DialogType.error:
        return _DialogConfig(
          icon: LucideIcons.circleAlert,
          iconColor: AppColors.error,
          backgroundColor: const Color(0xFFFFEBEE),
          buttonColor: AppColors.error,
        );
      case DialogType.warning:
        return _DialogConfig(
          icon: LucideIcons.circleHelp,
          iconColor: AppColors.warning,
          backgroundColor: const Color(0xFFFFF8E1),
          buttonColor: AppColors.warning,
        );
      case DialogType.info:
        return _DialogConfig(
          icon: LucideIcons.info,
          iconColor: AppColors.accent,
          backgroundColor: const Color(0xFFE1F5FE),
          buttonColor: AppColors.accent,
        );
    }
  }
}

class _DialogConfig {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color buttonColor;

  _DialogConfig({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.buttonColor,
  });
}

class PasienDataDialog extends StatelessWidget {
  final Pengguna pengguna;
  final RiwayatKunjungan? riwayat;
  final String? rawQrCode;

  const PasienDataDialog({
    super.key,
    required this.pengguna,
    this.riwayat,
    this.rawQrCode,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = pengguna.fotoProfil != null && pengguna.fotoProfil!.isNotEmpty;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppColors.surface,
      elevation: 10,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.transparent,
                      backgroundImage:
                          hasPhoto ? NetworkImage(pengguna.fotoProfil!) : null,
                      child: !hasPhoto
                          ? const Icon(LucideIcons.user,
                              color: AppColors.primary, size: 40)
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LucideIcons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Data Pasien',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.circleCheck,
                        size: 14, color: AppColors.success),
                    SizedBox(width: 6),
                    Text(
                      'Check-In Berhasil / Terverifikasi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      icon: LucideIcons.user,
                      label: 'Nama Pasien',
                      value: pengguna.namaPengguna.isNotEmpty
                          ? pengguna.namaPengguna
                          : '-',
                    ),
                    const Divider(height: 20, color: AppColors.border),
                    _buildDetailRow(
                      icon: LucideIcons.idCard,
                      label: 'ID Pasien / Rekam Medis',
                      value: '#${pengguna.id?.toString().toUpperCase() ?? 'PASIEN'}',
                    ),
                    const Divider(height: 20, color: AppColors.border),
                    _buildDetailRow(
                      icon: LucideIcons.mail,
                      label: 'Email',
                      value: pengguna.email.isNotEmpty ? pengguna.email : '-',
                    ),
                    const Divider(height: 20, color: AppColors.border),
                    _buildDetailRow(
                      icon: LucideIcons.phone,
                      label: 'Nomor Handphone',
                      value: (pengguna.noHp != null && pengguna.noHp!.isNotEmpty)
                          ? pengguna.noHp!
                          : 'Belum diisi',
                    ),
                    if (riwayat != null) ...[
                      const Divider(height: 20, color: AppColors.border),
                      _buildDetailRow(
                        icon: LucideIcons.calendar,
                        label: 'Tanggal Kunjungan',
                        value: riwayat!.tanggal,
                      ),
                      const Divider(height: 20, color: AppColors.border),
                      _buildDetailRow(
                        icon: LucideIcons.clock,
                        label: 'Jam Kunjungan',
                        value: '${riwayat!.jamMulai} - ${riwayat!.jamSelesai} WIB',
                      ),
                    ],
                    if (rawQrCode != null && rawQrCode!.isNotEmpty) ...[
                      const Divider(height: 20, color: AppColors.border),
                      _buildDetailRow(
                        icon: LucideIcons.qrCode,
                        label: 'Data QR Code',
                        value: rawQrCode!,
                        isCode: true,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    bool isCode = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isCode ? AppColors.primaryDark : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

