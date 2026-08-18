import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';
import 'riwayat_screen.dart';

class KonsultasiScreen extends StatefulWidget {
  final Dokter? selectedDokter;

  const KonsultasiScreen({super.key, this.selectedDokter});

  @override
  State<KonsultasiScreen> createState() => _KonsultasiScreenState();
}

class _KonsultasiScreenState extends State<KonsultasiScreen> {
  final AuthService _authService = AuthService();
  final DokterService _dokterService = DokterService();
  final PuskesmasService _puskesmasService = PuskesmasService();
  final MasterService _masterService = MasterService();
  final KunjunganService _kunjunganService = KunjunganService();

  final _formKey = GlobalKey<FormState>();

  List<Dokter> _dokterList = [];
  List<Puskesmas> _puskesmasList = [];
  List<JadwalDokter> _jadwalList = [];

  dynamic _selectedDokterId;
  dynamic _selectedPuskesmasId;
  dynamic _selectedJadwalId;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));

  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.selectedDokter != null) {
      _selectedDokterId = widget.selectedDokter!.id;
      _selectedPuskesmasId = widget.selectedDokter!.idPuskesmas;
      _selectedJadwalId = widget.selectedDokter!.idJadwal;
    }
    _loadFormData();
  }

  Future<void> _loadFormData() async {
    setState(() => _isLoading = true);
    try {
      final dokterList = await _dokterService.getAllDokter();
      final puskesmasList = await _puskesmasService.getAllPuskesmas();
      final jadwalList = await _masterService.getAllJadwal();

      if (mounted) {
        setState(() {
          _dokterList = dokterList;
          _puskesmasList = puskesmasList;
          _jadwalList = jadwalList;

          if (_selectedPuskesmasId == null && puskesmasList.isNotEmpty) {
            _selectedPuskesmasId = puskesmasList.first.id;
          }
          if (_selectedJadwalId == null && jadwalList.isNotEmpty) {
            _selectedJadwalId = jadwalList.first.id;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showError(
          context: context,
          title: 'Gagal Memuat Formulir',
          message: e.toString().replaceAll('Exception: ', ''),
        );
      }
    }
  }

  List<Dokter> get _availableDoctors {
    if (_selectedPuskesmasId == null) {
      return _dokterList;
    }
    return _dokterList.where((d) => d.idPuskesmas == _selectedPuskesmasId).toList();
  }

  List<JadwalDokter> get _availableJadwal {
    if (_selectedDokterId != null) {
      final doc = _dokterList.firstWhere(
        (d) => d.id == _selectedDokterId,
        orElse: () => _dokterList.first,
      );
      if (doc.jadwal != null) {
        return [doc.jadwal!];
      } else if (doc.idJadwal != null) {
        final found = _jadwalList.where((j) => j.id == doc.idJadwal).toList();
        if (found.isNotEmpty) return found;
      }
    }
    return _jadwalList;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final user = await _authService.getCurrentPengguna();
      if (user == null) {
        throw Exception('Sesi login berakhir. Silakan masuk kembali.');
      }

      final availableSchedules = _availableJadwal;
      final selectedJadwal = availableSchedules.firstWhere(
        (j) => j.id == _selectedJadwalId,
        orElse: () => availableSchedules.isNotEmpty
            ? availableSchedules.first
            : JadwalDokter(jamMulai: '08:00', jamSelesai: '12:00'),
      );

      final formattedDate =
          '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

      await _kunjunganService.createKunjungan(
        idPengguna: user.id,
        tanggal: formattedDate,
        jamMulai: selectedJadwal.jamMulai,
        jamSelesai: selectedJadwal.jamSelesai,
      );

      if (!mounted) return;

      await AppDialog.showSuccess(
        context: context,
        title: 'Pendaftaran Berhasil!',
        message: 'Jadwal kunjungan Anda telah terdaftar. Anda dapat melihat tiket kunjungan di menu Riwayat.',
        onConfirm: () {
          Navigator.of(context).pop();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const RiwayatScreen()),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      AppDialog.showError(
        context: context,
        title: 'Gagal Mendaftar',
        message: e.toString().replaceAll('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredDoctors = _availableDoctors;
    final schedules = _availableJadwal;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Konsultasi & Janji Temu',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(LucideIcons.info, color: AppColors.primary, size: 24),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Pilih tanggal dan puskesmas untuk melakukan pendaftaran antrean atau konsultasi dokter.',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.primaryDark,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Puskesmas Tujuan',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<dynamic>(
                      isExpanded: true,
                      initialValue: _selectedPuskesmasId,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
                        prefixIcon: const Icon(LucideIcons.hospital, color: AppColors.primary, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                      items: _puskesmasList.map((p) {
                        return DropdownMenuItem(
                          value: p.id,
                          child: Text(
                            p.distanceInKm != null
                                ? '${p.namaPuskesmas} (${p.distanceInKm!.toStringAsFixed(1)} KM)'
                                : p.namaPuskesmas,
                            softWrap: true,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedPuskesmasId = val;
                          final docs = _dokterList.where((d) => d.idPuskesmas == val).toList();
                          _selectedDokterId = docs.isNotEmpty ? docs.first.id : null;
                          if (_selectedDokterId != null) {
                            final doc = docs.first;
                            if (doc.idJadwal != null) {
                              _selectedJadwalId = doc.idJadwal;
                            } else if (doc.jadwal?.id != null) {
                              _selectedJadwalId = doc.jadwal!.id;
                            }
                          }
                        });
                      },
                      validator: (val) => val == null ? 'Pilih puskesmas tujuan' : null,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Pilih Dokter',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<dynamic>(
                      isExpanded: true,
                      key: ValueKey('dokter_dropdown_${_selectedPuskesmasId}_$_selectedDokterId'),
                      initialValue: _selectedDokterId,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
                        hintText: 'Pilih dokter bertugas',
                        prefixIcon: const Icon(LucideIcons.user, color: AppColors.primary, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                      items: filteredDoctors.map((d) {
                        return DropdownMenuItem(
                          value: d.id,
                          child: Text(
                            '${d.namaDokter} (${d.spesialisasi?.namaSpesialisasi ?? "Umum"})',
                            softWrap: true,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedDokterId = val;
                          if (val != null) {
                            final doc = _dokterList.firstWhere((d) => d.id == val);
                            if (doc.idJadwal != null) {
                              _selectedJadwalId = doc.idJadwal;
                            } else if (doc.jadwal?.id != null) {
                              _selectedJadwalId = doc.jadwal!.id;
                            }
                          }
                        });
                      },
                      validator: (val) => val == null ? 'Silakan pilih dokter' : null,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Tanggal Kunjungan',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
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
                                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const Text(
                              'Ubah',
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
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sesi Jam Praktik',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        if (_selectedDokterId != null)
                          const Text(
                            'Sesuai Shift Dokter',
                            style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<dynamic>(
                      isExpanded: true,
                      key: ValueKey('jadwal_dropdown_${_selectedDokterId}_$_selectedJadwalId'),
                      initialValue: schedules.any((s) => s.id == _selectedJadwalId)
                          ? _selectedJadwalId
                          : (schedules.isNotEmpty ? schedules.first.id : null),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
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
                      items: schedules.map((j) {
                        return DropdownMenuItem(
                          value: j.id,
                          child: Text(
                            'Shift: ${j.formattedJadwal} WIB',
                            softWrap: true,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedJadwalId = val),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Konfirmasi Pendaftaran',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
