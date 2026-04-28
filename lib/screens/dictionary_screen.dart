import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/compound_data.dart';
import '../models/compound_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_colors.dart';

class CompoundDictionaryScreen extends StatefulWidget {
  final List<String> unlockedIds;

  const CompoundDictionaryScreen({
    super.key,
    required this.unlockedIds,
  });

  @override
  State<CompoundDictionaryScreen> createState() =>
      _CompoundDictionaryScreenState();
}

class _CompoundDictionaryScreenState
    extends State<CompoundDictionaryScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  // Cache notes per senyawa supaya tidak reload terus
  final Map<String, String> _notesCache = {};

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── UPDATE: Edit catatan pribadi ──
  // Tidak pakai async di sini — kita load notes dulu di fungsi terpisah
  void _showEditNotesDialog(BuildContext ctx, CompoundModel compound) {
    final ctrl = TextEditingController(
      text: _notesCache[compound.id] ?? '',
    );

    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Text('📝 ', style: TextStyle(fontSize: 20)),
            Expanded(
              child: Text(
                'Catatan: ${compound.name}',
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          maxLength: 200,
          decoration: InputDecoration(
            hintText:
                'Tulis catatanmu di sini...\nContoh: "Ini keluar di ujian!"',
            hintStyle:
                GoogleFonts.nunito(color: Colors.grey, fontSize: 13),
            filled: true,
            fillColor: AppColors.primaryLight,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          style: GoogleFonts.nunito(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal',
                style: GoogleFonts.nunito(color: Colors.grey)),
          ),
          // Tombol simpan — async di dalam onPressed, bukan di level dialog
          ElevatedButton(
            onPressed: () => _saveNotes(ctx, compound, ctrl.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Simpan', style: GoogleFonts.nunito()),
          ),
        ],
      ),
    );
  }

  // Pisah fungsi async biar tidak ada async gap di context
  Future<void> _saveNotes(
      BuildContext ctx, CompoundModel compound, String text) async {
    final notes = text.trim();
    await _firestoreService.updateNotes(compound.id, notes);
    if (!mounted) return;
    setState(() => _notesCache[compound.id] = notes);
    Navigator.pop(ctx);
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content:
            Text('Catatan disimpan! ✓', style: GoogleFonts.nunito()),
        backgroundColor: AppColors.successGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Load notes dari Firestore lalu buka dialog
  Future<void> _loadAndShowNotes(CompoundModel compound) async {
    if (!_notesCache.containsKey(compound.id)) {
      final notes = await _firestoreService.getNotes(compound.id);
      if (!mounted) return;
      setState(() => _notesCache[compound.id] = notes);
    }
    if (!mounted) return;
    // Ambil context setelah mounted check — sudah aman
    _showEditNotesDialog(context, compound);
  }

  // ── DELETE: Reset seluruh koleksi ──
  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          '🔄 Reset Koleksi?',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Semua senyawa yang sudah kamu temukan akan dihapus '
          'dan kamu mulai dari nol lagi.\n\nYakin mau reset?',
          style: GoogleFonts.nunito(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal',
                style: GoogleFonts.nunito(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => _doReset(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Ya, Reset!', style: GoogleFonts.nunito()),
          ),
        ],
      ),
    );
  }

  // Pisah fungsi async reset
  Future<void> _doReset() async {
    Navigator.pop(context);
    for (final id in widget.unlockedIds) {
      await _firestoreService.deleteCompound(id);
    }
    if (!mounted) return;
    setState(() => _notesCache.clear());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Koleksi direset! Mulai petualangan baru 🚀',
          style: GoogleFonts.nunito(),
        ),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAllUnlocked =
        widget.unlockedIds.length >= compoundList.length;

    final displayList = _searchQuery.isEmpty
        ? compoundList
        : compoundList.where((c) {
            final isUnlocked = widget.unlockedIds.contains(c.id);
            if (!isUnlocked) return false;
            final q = _searchQuery.toLowerCase();
            return c.name.toLowerCase().contains(q) ||
                c.formula.toLowerCase().contains(q);
          }).toList();

    return Scaffold(
      backgroundColor: AppColors.primaryLight,
      body: Column(
        children: [
          // ── Search Bar ──
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.primary,
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              style: GoogleFonts.nunito(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.2),
                hintText: 'Cari nama senyawa atau rumus kimia...',
                hintStyle: GoogleFonts.nunito(
                    color: Colors.white70, fontSize: 14),
                prefixIcon:
                    const Icon(Icons.search, color: Colors.white),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear,
                            color: Colors.white70),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          // ── Progress counter + tombol reset ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Text(
                  '${widget.unlockedIds.length}/${compoundList.length} senyawa ditemukan',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
                const Spacer(),
                if (isAllUnlocked)
                  // Tombol reset — muncul kalau semua senyawa sudah unlock
                  GestureDetector(
                    onTap: _showResetDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.refresh,
                              size: 14,
                              color: Colors.red.shade400),
                          const SizedBox(width: 4),
                          Text(
                            'Reset Koleksi',
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.red.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  // Progress bar kalau belum semua unlock
                  SizedBox(
                    width: 100,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: compoundList.isEmpty
                            ? 0
                            : widget.unlockedIds.length /
                                compoundList.length,
                        backgroundColor: Colors.grey.shade200,
                        color: AppColors.successGreen,
                        minHeight: 8,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ── List senyawa ──
          Expanded(
            child: displayList.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: displayList.length,
                    itemBuilder: (context, index) {
                      final compound = displayList[index];
                      final isUnlocked =
                          widget.unlockedIds.contains(compound.id);
                      return _buildCompoundCard(
                          compound, isUnlocked);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompoundCard(CompoundModel compound, bool isUnlocked) {
    // ── LOCKED: tampilan tanda tanya ──
    if (!isUnlocked) {
      return Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        color: Colors.grey.shade100,
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: Colors.grey.shade200,
            child: const Text('?',
                style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 20)),
          ),
          title: Text('???',
              style: GoogleFonts.nunito(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 2)),
          subtitle: Text(
            'Temukan senyawa ini di Lab Mixing!',
            style: GoogleFonts.nunito(
                fontSize: 12,
                color: Colors.grey.shade500,
                fontStyle: FontStyle.italic),
          ),
          trailing:
              const Icon(Icons.lock_outline, color: Colors.grey),
        ),
      );
    }

    // ── UNLOCKED: tampilan lengkap ──
    final notes = _notesCache[compound.id] ?? '';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        shape:
            const RoundedRectangleBorder(side: BorderSide.none),
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: Text(compound.formula[0],
              style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold)),
        ),
        title: Text(compound.name,
            style:
                GoogleFonts.nunito(fontWeight: FontWeight.bold)),
        subtitle: Text(compound.formula,
            style: GoogleFonts.nunito(
                color: AppColors.primary,
                fontWeight: FontWeight.w600)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.successGreen.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text('✓ Ditemukan',
              style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.successGreen)),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 8),
                _infoRow('Wujud', compound.wujud),
                const SizedBox(height: 6),
                _infoRow('Rumus', compound.formula),
                const SizedBox(height: 10),

                // Fun fact box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('💡 Fun Fact',
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: AppColors.primaryDark)),
                      const SizedBox(height: 4),
                      Text(compound.funFact,
                          style: GoogleFonts.nunito(
                              fontSize: 13,
                              color: Colors.grey[700])),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                Text(compound.description,
                    style: GoogleFonts.nunito(
                        fontSize: 13, color: Colors.grey[600])),
                const SizedBox(height: 12),

                // ── Catatan pribadi (UPDATE) ──
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: notes.isEmpty
                        ? Colors.grey.shade50
                        : Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: notes.isEmpty
                          ? Colors.grey.shade200
                          : Colors.amber.shade200,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text('📝 Catatan Kamu',
                                style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        Colors.amber.shade800)),
                            const SizedBox(height: 4),
                            Text(
                              notes.isEmpty
                                  ? 'Belum ada catatan. Tap + untuk tambah!'
                                  : notes,
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                color: notes.isEmpty
                                    ? Colors.grey
                                    : Colors.black87,
                                fontStyle: notes.isEmpty
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Tombol edit — panggil _loadAndShowNotes (tidak async gap)
                      IconButton(
                        onPressed: () =>
                            _loadAndShowNotes(compound),
                        icon: Icon(
                          notes.isEmpty
                              ? Icons.add_circle_outline
                              : Icons.edit_outlined,
                          color: Colors.amber.shade700,
                        ),
                        tooltip: 'Edit catatan',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        Text('$label: ',
            style: GoogleFonts.nunito(
                fontWeight: FontWeight.bold, fontSize: 13)),
        Text(value, style: GoogleFonts.nunito(fontSize: 13)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔍', style: TextStyle(fontSize: 50)),
          const SizedBox(height: 16),
          Text('Senyawa tidak ditemukan',
              style: GoogleFonts.nunito(
                  color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Coba cari dengan nama atau rumus lain',
              style: GoogleFonts.nunito(
                  color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}