import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';
import 'konsultasi_screen.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final AuthService _authService = AuthService();
  final KunjunganService _kunjunganService = KunjunganService();
  final MasterService _masterService = MasterService();

  List<RiwayatKunjungan> _riwayatList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRiwayat();
  }

  Future<void> _loadRiwayat() async {
    setState(() => _isLoading = true);
    try {
      final user = await _authService.getCurrentPengguna();
      if (user != null) {
        final list = await _kunjunganService.getRiwayatByPengguna(user.id);
        if (mounted) {
          setState(() {
            _riwayatList = list;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showError(
          context: context,
          title: 'Gagal Memuat Riwayat',
          message: e.toString().replaceAll('Exception: ', ''),
        );
      }
    }
  }

  void _showTiketModal(RiwayatKunjungan riwayat) {
    final qrData = 'SEHATSELALU-VISIT-${riwayat.id}-${riwayat.tanggal}';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Tiket Kunjungan & Antrean',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tunjukkan QR Code ini kepada petugas puskesmas untuk check-in',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 190.0,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppColors.primaryDark,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Nomor Tiket:', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        Text(
                          '#${riwayat.id.toString().substring(0, riwayat.id.toString().length > 8 ? 8 : riwayat.id.toString().length).toUpperCase()}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tanggal:', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        Text(
                          riwayat.tanggal,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Jam Kunjungan:', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        Text(
                          '${riwayat.jamMulai} - ${riwayat.jamSelesai} WIB',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ],
                    ),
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showRescheduleModal(RiwayatKunjungan riwayat) async {
    List<JadwalDokter> listJadwal = [];
    try {
      listJadwal = await _masterService.getAllJadwal();
    } catch (_) {}

    DateTime selectedDate = DateTime.tryParse(riwayat.tanggal) ?? DateTime.now();
    if (selectedDate.isBefore(DateTime.now())) {
      selectedDate = DateTime.now();
    }

    String selectedJamMulai = riwayat.jamMulai;
    String selectedJamSelesai = riwayat.jamSelesai;

    if (!mounted) return;

    await showModalBottomSheet(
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
                    'Ubah Jadwal Kunjungan (Reschedule)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Pilih tanggal atau sesi shift baru untuk janji kunjungan Anda.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Tanggal Kunjungan Baru',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                      );
                      if (picked != null) {
                        setModalState(() => selectedDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(LucideIcons.calendar, color: AppColors.primary, size: 20),
                              const SizedBox(width: 12),
                              Text(
                                '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const Text(
                            'Ganti Tanggal',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Sesi Jam Praktik Baru',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: '$selectedJamMulai-$selectedJamSelesai',
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.background,
                      prefixIcon: const Icon(LucideIcons.clock, color: AppColors.primary, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    items: listJadwal.isNotEmpty
                        ? listJadwal.map((j) {
                            return DropdownMenuItem(
                              value: '${j.jamMulai}-${j.jamSelesai}',
                              child: Text('Shift: ${j.formattedJadwal} WIB'),
                            );
                          }).toList()
                        : [
                            DropdownMenuItem(
                              value: '$selectedJamMulai-$selectedJamSelesai',
                              child: Text('Shift: $selectedJamMulai - $selectedJamSelesai WIB'),
                            ),
                          ],
                    onChanged: (val) {
                      if (val != null) {
                        final parts = val.split('-');
                        if (parts.length == 2) {
                          setModalState(() {
                            selectedJamMulai = parts[0];
                            selectedJamSelesai = parts[1];
                          });
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      final formattedDate =
                          '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
                      await _handleUpdateJadwal(
                        riwayatId: riwayat.id,
                        tanggal: formattedDate,
                        jamMulai: selectedJamMulai,
                        jamSelesai: selectedJamSelesai,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Simpan Perubahan Jadwal',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleUpdateJadwal({
    required dynamic riwayatId,
    required String tanggal,
    required String jamMulai,
    required String jamSelesai,
  }) async {
    setState(() => _isLoading = true);
    try {
      await _kunjunganService.updateKunjungan(
        id: riwayatId,
        tanggal: tanggal,
        jamMulai: jamMulai,
        jamSelesai: jamSelesai,
      );

      await _loadRiwayat();

      if (!mounted) return;
      await AppDialog.showSuccess(
        context: context,
        title: 'Jadwal Diperbarui',
        message: 'Jadwal kunjungan Anda berhasil diubah.',
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showError(
          context: context,
          title: 'Gagal Mengubah Jadwal',
          message: e.toString().replaceAll('Exception: ', ''),
        );
      }
    }
  }

  Future<void> _handleCancelKunjungan(RiwayatKunjungan riwayat) async {
    final confirm = await AppDialog.showConfirmation(
      context: context,
      title: 'Batalkan Kunjungan',
      message: 'Apakah Anda yakin ingin membatalkan jadwal kunjungan pada tanggal ${riwayat.tanggal} (${riwayat.jamMulai} - ${riwayat.jamSelesai} WIB)? Tiket antrean akan dihapus.',
      confirmText: 'Ya, Batalkan',
      cancelText: 'Kembali',
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      await _kunjunganService.deleteKunjungan(riwayat.id);
      await _loadRiwayat();

      if (!mounted) return;
      await AppDialog.showSuccess(
        context: context,
        title: 'Kunjungan Dibatalkan',
        message: 'Pendaftaran kunjungan Anda berhasil dibatalkan.',
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showError(
          context: context,
          title: 'Gagal Membatalkan',
          message: e.toString().replaceAll('Exception: ', ''),
        );
      }
    }
  }

  void _openScanner() {
    bool isScanned = false;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (scannerContext) => Scaffold(
          appBar: AppBar(
            title: const Text('Scan QR Code Check-In'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: MobileScanner(
            onDetect: (capture) async {
              if (isScanned) return;
              final barcodes = capture.barcodes;
              if (barcodes.isNotEmpty) {
                isScanned = true;
                final code = barcodes.first.rawValue ?? '';
                Navigator.of(scannerContext).pop();
                await _handleScannedQrCode(code);
              }
            },
          ),
        ),
      ),
    );
  }

  Future<void> _handleScannedQrCode(String code) async {
    final validationResult = BarcodeValidator.validate(code);

    if (!validationResult.isValid) {
      AppDialog.showError(
        context: context,
        title: 'Barcode Tidak Valid',
        message: validationResult.message,
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    Pengguna? scannedPasien;
    RiwayatKunjungan? matchedRiwayat;

    try {
      final type = validationResult.barcodeType;
      final parsed = validationResult.parsedData;

      if (type == BarcodeValidator.typeTiketKunjungan && parsed != null) {
        final visitId = parsed['visitId']?.toString();
        if (visitId != null) {
          for (final item in _riwayatList) {
            if (item.id.toString() == visitId || code.contains(item.id.toString())) {
              matchedRiwayat = item;
              scannedPasien = item.pengguna;
              break;
            }
          }

          if (matchedRiwayat == null) {
            final visit = await _kunjunganService.getKunjunganById(visitId);
            if (visit != null) {
              matchedRiwayat = visit;
              scannedPasien = visit.pengguna;
            }
          }
        }
      } else if (type == BarcodeValidator.typeIdPasien && parsed != null) {
        final userId = parsed['userId'];
        if (userId != null) {
          scannedPasien = await _authService.getPenggunaById(userId);
        }
      } else if (type == BarcodeValidator.typeJsonPasien && parsed != null) {
        try {
          scannedPasien = Pengguna.fromJson(parsed);
        } catch (_) {}
      }

      scannedPasien ??= await _authService.getCurrentPengguna();

      if (matchedRiwayat != null) {
        try {
          final updatedVisit = await _kunjunganService.updateStatusKunjungan(
            id: matchedRiwayat.id,
            status: 'Selesai',
          );
          matchedRiwayat = updatedVisit;
        } catch (_) {
          if (matchedRiwayat != null) {
            matchedRiwayat = matchedRiwayat.copyWith(status: 'Selesai');
          }
        }
      }
    } catch (_) {}

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    if (scannedPasien != null) {
      await AppDialog.showDataPasien(
        context: context,
        pengguna: scannedPasien,
        riwayat: matchedRiwayat,
        rawQrCode: code,
      );
      await _loadRiwayat();
    } else {
      AppDialog.showError(
        context: context,
        title: 'Data Tidak Ditemukan',
        message: 'Tidak dapat memuat data pasien',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Riwayat Kunjungan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.scanLine, color: AppColors.primary),
            tooltip: 'Scan QR Check-in',
            onPressed: _openScanner,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _riwayatList.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            LucideIcons.calendarX,
                            size: 64,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Belum Ada Kunjungan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Anda belum memiliki jadwal pendaftaran kunjungan puskesmas.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (context) => const KonsultasiScreen()),
                            );
                          },
                          icon: const Icon(LucideIcons.plus, size: 18),
                          label: const Text('Buat Janji Kunjungan'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadRiwayat,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _riwayatList.length,
                    itemBuilder: (context, index) {
                      final riwayat = _riwayatList[index];
                      return _buildRiwayatCard(riwayat);
                    },
                  ),
                ),
    );
  }

  Widget _buildRiwayatCard(RiwayatKunjungan riwayat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.calendar, size: 14, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      riwayat.tanggal,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(riwayat.status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(LucideIcons.clock, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                'Sesi Jam: ${riwayat.jamMulai} - ${riwayat.jamSelesai} WIB',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showTiketModal(riwayat),
                  icon: const Icon(LucideIcons.qrCode, size: 15),
                  label: const Text('Tiket QR', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showRescheduleModal(riwayat),
                  icon: const Icon(LucideIcons.calendarClock, size: 15),
                  label: const Text('Reschedule', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0288D1),
                    side: const BorderSide(color: Color(0xFF0288D1)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _handleCancelKunjungan(riwayat),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Icon(LucideIcons.trash2, size: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    IconData icon;
    String label = status;

    if (status == 'Selesai') {
      bgColor = const Color(0xFFE8F5E9);
      textColor = AppColors.success;
      icon = LucideIcons.circleCheck;
    } else if (status == 'Batal' || status == 'Dibatalkan') {
      bgColor = const Color(0xFFFFEBEE);
      textColor = AppColors.error;
      icon = LucideIcons.circleX;
    } else {
      bgColor = const Color(0xFFE0F2FE);
      textColor = AppColors.info;
      icon = LucideIcons.clock;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
