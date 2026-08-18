import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';
import 'detail_dokter_screen.dart';
import 'konsultasi_screen.dart';

class ListDokterScreen extends StatefulWidget {
  final dynamic initialSpesialisasiId;

  const ListDokterScreen({super.key, this.initialSpesialisasiId});

  @override
  State<ListDokterScreen> createState() => _ListDokterScreenState();
}

class _ListDokterScreenState extends State<ListDokterScreen> {
  final DokterService _dokterService = DokterService();
  final MasterService _masterService = MasterService();

  final TextEditingController _searchController = TextEditingController();
  List<Dokter> _allDokter = [];
  List<Dokter> _filteredDokter = [];
  List<SpesialisasiDokter> _spesialisasiList = [];
  dynamic _selectedSpesialisasiId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedSpesialisasiId = widget.initialSpesialisasiId;
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final dokterList = await _dokterService.getAllDokter(
        idSpesialisasi: _selectedSpesialisasiId,
      );
      final spesialisasiList = await _masterService.getAllSpesialisasi();

      if (mounted) {
        setState(() {
          _allDokter = dokterList;
          _filteredDokter = dokterList;
          _spesialisasiList = spesialisasiList;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showError(
          context: context,
          title: 'Gagal Memuat',
          message: e.toString().replaceAll('Exception: ', ''),
        );
      }
    }
  }

  void _filterSearch(String query) {
    if (query.trim().isEmpty) {
      setState(() => _filteredDokter = _allDokter);
    } else {
      setState(() {
        _filteredDokter = _allDokter.where((d) {
          final nameMatch = d.namaDokter.toLowerCase().contains(query.toLowerCase());
          final specMatch = d.spesialisasi?.namaSpesialisasi.toLowerCase().contains(query.toLowerCase()) ?? false;
          final puskesmasMatch = d.puskesmas?.namaPuskesmas.toLowerCase().contains(query.toLowerCase()) ?? false;
          return nameMatch || specMatch || puskesmasMatch;
        }).toList();
      });
    }
  }

  void _onSelectSpesialisasi(dynamic id) {
    setState(() {
      _selectedSpesialisasiId = (_selectedSpesialisasiId == id) ? null : id;
    });
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Daftar Dokter',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: _filterSearch,
                  decoration: InputDecoration(
                    hintText: 'Cari dokter, spesialisasi, atau puskesmas...',
                    prefixIcon: const Icon(LucideIcons.search, color: AppColors.primary, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(LucideIcons.x, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _filterSearch('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (_spesialisasiList.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _spesialisasiList.length + 1,
                      separatorBuilder: (context, index) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          final isSelected = _selectedSpesialisasiId == null;
                          return ChoiceChip(
                            checkmarkColor: Colors.white,
                            label: const Text('Semua'),
                            selected: isSelected,
                            onSelected: (_) => _onSelectSpesialisasi(null),
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surface,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          );
                        }
                        final spec = _spesialisasiList[index - 1];
                        final isSelected = _selectedSpesialisasiId == spec.id;
                        return ChoiceChip(
                          checkmarkColor: Colors.white,
                          label: Text(spec.namaSpesialisasi),
                          selected: isSelected,
                          onSelected: (_) => _onSelectSpesialisasi(spec.id),
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _filteredDokter.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(LucideIcons.searchX, size: 64, color: AppColors.textMuted),
                            const SizedBox(height: 12),
                            const Text(
                              'Tidak ada dokter ditemukan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredDokter.length,
                          itemBuilder: (context, index) {
                            final dokter = _filteredDokter[index];
                            return _buildDokterCard(dokter);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildDokterCard(Dokter dokter) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => DetailDokterScreen(dokter: dokter),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryLight,
                    backgroundImage: dokter.fotoProfil != null && dokter.fotoProfil!.isNotEmpty
                        ? NetworkImage(dokter.fotoProfil!)
                        : null,
                    child: dokter.fotoProfil == null || dokter.fotoProfil!.isEmpty
                        ? const Icon(LucideIcons.user, color: AppColors.primary, size: 28)
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dokter.namaDokter,
                          softWrap: true,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            dokter.spesialisasi?.namaSpesialisasi ?? 'Dokter',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24, color: AppColors.border),
              Row(
                children: [
                  const Icon(LucideIcons.mapPin, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      dokter.puskesmas?.namaPuskesmas ?? 'Puskesmas',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(LucideIcons.clock, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      dokter.jadwal?.formattedJadwal ?? 'Jadwal Praktik',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => DetailDokterScreen(dokter: dokter),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Lihat Detail',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => KonsultasiScreen(selectedDokter: dokter),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Buat Janji',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
