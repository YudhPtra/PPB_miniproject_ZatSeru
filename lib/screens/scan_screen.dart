import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/scan_service.dart';
import '../services/firestore_service.dart';
import '../utils/app_colors.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _scanService = ScanService();
  final _firestoreService = FirestoreService();
  final _picker = ImagePicker();

  File? _selectedImage;
  ScanResult? _result;
  bool _isLoading = false;
  String? _errorMessage;
  Set<String> _newlyUnlocked = {};

  // ── Ambil gambar dengan sistem Permission Handling ──────────────
  Future<void> _pickImage(ImageSource source) async {
    final permission = source == ImageSource.camera
        ? Permission.camera
        : Permission.photos;

    final status = await permission.request();

    if (status.isGranted) {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1280,
      );
      if (picked == null) return;

      setState(() {
        _selectedImage = File(picked.path);
        _result = null;
        _errorMessage = null;
        _newlyUnlocked = {};
      });

      await _runScan();
    } else if (status.isPermanentlyDenied) {
      if (mounted) _showPermissionDeniedDialog(source);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              source == ImageSource.camera
                  ? 'Izin kamera diperlukan untuk scan objek'
                  : 'Izin galeri diperlukan untuk memilih foto',
              style: GoogleFonts.nunito(),
            ),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showPermissionDeniedDialog(ImageSource source) {
    final isCamera = source == ImageSource.camera;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          isCamera ? '🔒 Izin Kamera' : '🔒 Izin Galeri',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
        ),
        content: Text(
          isCamera
              ? 'Izin kamera diblokir. Buka Pengaturan → Aplikasi → ZatSeru → Izin, lalu aktifkan Kamera.'
              : 'Izin galeri diblokir. Buka Pengaturan → Aplikasi → ZatSeru → Izin, lalu aktifkan Foto & Video.',
          style: GoogleFonts.nunito(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Nanti',
                style: GoogleFonts.nunito(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text('Buka Pengaturan',
                style: GoogleFonts.nunito(
                    color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Future<void> _runScan() async {
    if (_selectedImage == null) return;

    setState(() => _isLoading = true);

    final alive = await _scanService.isApiAlive();
    if (!alive) {
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Server tidak bisa dijangkau.\nPastikan Flask API sudah berjalan!';
      });
      return;
    }

    final result = await _scanService.scanImage(_selectedImage!);

    if (result == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memproses gambar. Coba lagi ya!';
      });
      return;
    }

    final unlocked = <String>{};
    for (final compound in result.compounds) {
      await _firestoreService.unlockCompound(compound.id);
      unlocked.add(compound.id);
    }

    setState(() {
      _result = result;
      _isLoading = false;
      _newlyUnlocked = unlocked;
    });
  }

  void _reset() {
    setState(() {
      _selectedImage = null;
      _result = null;
      _errorMessage = null;
      _newlyUnlocked = {};
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildImageArea(),
              const SizedBox(height: 20),
              _buildActionButtons(),
              const SizedBox(height: 24),
              if (_isLoading) _buildLoadingState(),
              if (_errorMessage != null) _buildErrorState(),
              if (_result != null && !_isLoading) _buildResultArea(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🔍 Scan Objek',
          style: GoogleFonts.nunito(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
          ),
        ),
        Text(
          'Foto benda di sekitarmu, temukan senyawa kimianya!',
          style: GoogleFonts.nunito(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildImageArea() {
    return GestureDetector(
      onTap: () => _showSourcePicker(),
      child: Container(
        height: 240,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            // UPDATE: .withValues(alpha: ...)
            color: AppColors.primary.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: _selectedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(_selectedImage!, fit: BoxFit.cover),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined,
                      size: 56, color: AppColors.primary),
                  const SizedBox(height: 12),
                  Text(
                    'Tap untuk ambil foto\natau pilih dari galeri',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: Icons.camera_alt_rounded,
            label: 'Kamera',
            onTap: () => _pickImage(ImageSource.camera),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionButton(
            icon: Icons.photo_library_rounded,
            label: 'Galeri',
            onTap: () => _pickImage(ImageSource.gallery),
          ),
        ),
        if (_selectedImage != null) ...[
          const SizedBox(width: 12),
          _ActionButton(
            icon: Icons.refresh_rounded,
            label: 'Reset',
            onTap: _reset,
            outlined: true,
          ),
        ],
      ],
    );
  }

  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            'Bohr lagi menganalisis...',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          Text(
            'Deteksi objek & cari senyawa',
            style: GoogleFonts.nunito(color: Colors.grey[500], fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // UPDATE: .withValues(alpha: ...)
        color: AppColors.errorRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.errorRed.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Text('😵', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: GoogleFonts.nunito(
                color: AppColors.errorRed,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultArea() {
    final result = _result!;
    if (result.compounds.isEmpty) {
      return _buildNoCompoundFound(result.detectedObjects);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (result.detectedObjects.isNotEmpty) ...[
          _SectionTitle('🎯 Objek Terdeteksi: ${result.detectedObjects.join(', ')}'),
          const SizedBox(height: 16),
        ],
        _SectionTitle('⚗️ Senyawa Ditemukan (${result.compounds.length})'),
        const SizedBox(height: 12),
        ...result.compounds.map((c) => _CompoundCard(
              compound: c,
              isNewlyUnlocked: _newlyUnlocked.contains(c.id),
            )),
      ],
    );
  }

  Widget _buildNoCompoundFound(List<String> objects) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text('🤔', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            objects.isEmpty
                ? 'Tidak ada objek yang terdeteksi'
                : 'Objek terdeteksi: ${objects.join(', ')}\ntapi belum ada senyawa yang terpetakan',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coba foto objek lain seperti botol minum, makanan, atau tanaman!',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(fontSize: 13, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  void _showSourcePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Pilih Sumber Gambar',
                style: GoogleFonts.nunito(
                    fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
              title: Text('Kamera', style: GoogleFonts.nunito()),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppColors.primary),
              title: Text('Galeri', style: GoogleFonts.nunito()),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool outlined;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : AppColors.primary,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.primary,
            width: outlined ? 2 : 0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: outlined ? AppColors.primary : Colors.white,
                size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.nunito(
                color: outlined ? AppColors.primary : Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: AppColors.primaryDark,
      ),
    );
  }
}

class _CompoundCard extends StatefulWidget {
  final ScannedCompound compound;
  final bool isNewlyUnlocked;

  const _CompoundCard({
    required this.compound,
    required this.isNewlyUnlocked,
  });

  @override
  State<_CompoundCard> createState() => _CompoundCardState();
}

class _CompoundCardState extends State<_CompoundCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.compound;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: widget.isNewlyUnlocked
            ? Border.all(color: AppColors.successGreen, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            // UPDATE: .withValues(alpha: ...)
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    c.formula,
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            c.name,
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                          if (widget.isNewlyUnlocked) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.successGreen,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'UNLOCK!',
                                style: GoogleFonts.nunito(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        'Ditemukan via: ${c.foundVia} (${(c.confidence * 100).toStringAsFixed(0)}%)',
                        style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  icon: Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                // UPDATE: .withValues(alpha: ...)
                color: AppColors.warningAmber.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '💡 ${c.reason}',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: const Color(0xFF8B6914),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow('Wujud', c.wujud),
                  const SizedBox(height: 8),
                  Text(c.description, style: GoogleFonts.nunito(fontSize: 13, color: Colors.grey[700])),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('🤩 '),
                        Expanded(
                          child: Text(
                            c.funFact,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('$label: ', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey[600])),
        Text(value, style: GoogleFonts.nunito(fontSize: 13, color: Colors.black87)),
      ],
    );
  }
}