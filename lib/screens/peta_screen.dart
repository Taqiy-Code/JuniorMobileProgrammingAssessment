import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

class PetaScreen extends StatefulWidget {
  const PetaScreen({super.key});

  @override
  State<PetaScreen> createState() => _PetaScreenState();
}

class _PetaScreenState extends State<PetaScreen> {
  final MapController _mapController = MapController();
  final PuskesmasService _puskesmasService = PuskesmasService();
  final LocationService _locationService = LocationService();

  List<Puskesmas> _puskesmasList = [];
  LatLng? _userLocation;
  Puskesmas? _selectedPuskesmas;
  bool _isLoading = true;

  static const LatLng _defaultCenter = LatLng(-1.860166, 106.115833);

  @override
  void initState() {
    super.initState();
    _initMapData();
  }

  Future<void> _initMapData() async {
    setState(() => _isLoading = true);
    try {
      try {
        final position = await _locationService.getCurrentLocation();
        _userLocation = LatLng(position.latitude, position.longitude);
      } catch (_) {}

      final puskesmasList = await _puskesmasService.getPuskesmasNearUser(
        userLat: _userLocation?.latitude,
        userLng: _userLocation?.longitude,
      );

      if (mounted) {
        setState(() {
          _puskesmasList = puskesmasList;
          if (puskesmasList.isNotEmpty) {
            _selectedPuskesmas = puskesmasList.first;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showError(
          context: context,
          title: 'Gagal Memuat Peta',
          message: e.toString().replaceAll('Exception: ', ''),
        );
      }
    }
  }

  int get _currentIndex {
    if (_selectedPuskesmas == null || _puskesmasList.isEmpty) return 0;
    final index = _puskesmasList.indexWhere((p) => p.id == _selectedPuskesmas!.id);
    return index != -1 ? index : 0;
  }

  void _selectPreviousPuskesmas() {
    if (_puskesmasList.isEmpty) return;
    int newIndex = _currentIndex - 1;
    if (newIndex < 0) {
      newIndex = _puskesmasList.length - 1;
    }
    final p = _puskesmasList[newIndex];
    setState(() => _selectedPuskesmas = p);
    _mapController.move(LatLng(p.latitude, p.longitude), 15.0);
  }

  void _selectNextPuskesmas() {
    if (_puskesmasList.isEmpty) return;
    int newIndex = _currentIndex + 1;
    if (newIndex >= _puskesmasList.length) {
      newIndex = 0;
    }
    final p = _puskesmasList[newIndex];
    setState(() => _selectedPuskesmas = p);
    _mapController.move(LatLng(p.latitude, p.longitude), 15.0);
  }

  void _recenterMap() {
    if (_userLocation != null) {
      _mapController.move(_userLocation!, 14.0);
    } else if (_puskesmasList.isNotEmpty) {
      _mapController.move(
        LatLng(_puskesmasList.first.latitude, _puskesmasList.first.longitude),
        13.0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final centerPoint = _userLocation ??
        (_puskesmasList.isNotEmpty
            ? LatLng(_puskesmasList.first.latitude, _puskesmasList.first.longitude)
            : _defaultCenter);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Peta Puskesmas Terdekat',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.refreshCw, color: AppColors.primary, size: 20),
            tooltip: 'Segarkan Lokasi',
            onPressed: _initMapData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: centerPoint,
                    initialZoom: 13.0,
                    minZoom: 4.0,
                    maxZoom: 18.0,
                    onTap: (tapPosition, point) {
                      setState(() => _selectedPuskesmas = null);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.sehatselalu.app',
                    ),
                    MarkerLayer(
                      markers: [
                        if (_userLocation != null)
                          Marker(
                            point: _userLocation!,
                            width: 50,
                            height: 50,
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade700,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    LucideIcons.locateFixed,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ..._puskesmasList.map((p) {
                          final isSelected = _selectedPuskesmas?.id == p.id;
                          return Marker(
                            point: LatLng(p.latitude, p.longitude),
                            width: isSelected ? 56 : 44,
                            height: isSelected ? 56 : 44,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedPuskesmas = p;
                                });
                                _mapController.move(LatLng(p.latitude, p.longitude), 14.5);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected ? AppColors.primary : AppColors.primaryLight,
                                    width: isSelected ? 3.5 : 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isSelected ? AppColors.primary : AppColors.primaryLight)
                                          .withValues(alpha: 0.4),
                                      blurRadius: isSelected ? 12 : 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: p.foto != null && p.foto!.isNotEmpty
                                      ? Image.network(
                                          p.foto!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Container(
                                            color: isSelected ? AppColors.primary : AppColors.primaryLight,
                                            child: Icon(
                                              LucideIcons.hospital,
                                              color: isSelected ? Colors.white : AppColors.primary,
                                              size: isSelected ? 22 : 18,
                                            ),
                                          ),
                                        )
                                      : Container(
                                          color: isSelected ? AppColors.primary : AppColors.primaryLight,
                                          child: Icon(
                                            LucideIcons.hospital,
                                            color: isSelected ? Colors.white : AppColors.primary,
                                            size: isSelected ? 22 : 18,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: FloatingActionButton.small(
                    heroTag: 'recenter_map',
                    onPressed: _recenterMap,
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.primary,
                    child: const Icon(LucideIcons.locateFixed, size: 20),
                  ),
                ),
                if (_selectedPuskesmas != null)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 20,
                    child: _buildPuskesmasCard(_selectedPuskesmas!),
                  ),
              ],
            ),
    );
  }

  Widget _buildPuskesmasCard(Puskesmas puskesmas) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: puskesmas.foto != null && puskesmas.foto!.isNotEmpty
                    ? Image.network(
                        puskesmas.foto!,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            LucideIcons.hospital,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                      )
                    : Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          LucideIcons.hospital,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      puskesmas.namaPuskesmas,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      puskesmas.distanceInKm != null
                          ? '${puskesmas.distanceInKm!.toStringAsFixed(1)} KM dari titik Anda'
                          : 'Puskesmas',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(LucideIcons.x, size: 20, color: AppColors.textMuted),
                onPressed: () => setState(() => _selectedPuskesmas = null),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _selectPreviousPuskesmas,
                  icon: const Icon(LucideIcons.chevronLeft, size: 18),
                  label: const Text(
                    'Sebelumnya',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_currentIndex + 1}/${_puskesmasList.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _selectNextPuskesmas,
                  icon: const Icon(LucideIcons.chevronRight, size: 18),
                  label: const Text(
                    'Selanjutnya',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
