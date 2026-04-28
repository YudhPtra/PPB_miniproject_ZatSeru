import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/element_data.dart';
import '../models/element_model.dart';
import '../utils/app_colors.dart';
import '../widgets/element_card.dart';

class PeriodicScreen extends StatefulWidget {
  const PeriodicScreen({super.key});

  @override
  State<PeriodicScreen> createState() => _PeriodicScreenState();
}

class _PeriodicScreenState extends State<PeriodicScreen> {
  final _searchController = TextEditingController();
  String _selectedGroup = 'Semua';
  String _searchQuery = '';

  // Semua golongan unik dari data
  List<String> get _groups {
    final groups = elementList.map((e) => e.group).toSet().toList()..sort();
    return ['Semua', ...groups];
  }

  List<ElementModel> get _filtered {
    return elementList.where((e) {
      final matchGroup =
          _selectedGroup == 'Semua' || e.group == _selectedGroup;
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          e.name.toLowerCase().contains(q) ||
          e.symbol.toLowerCase().contains(q);
      return matchGroup && matchSearch;
    }).toList();
  }

  void _showElementDetail(ElementModel el) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [el.color, el.color.withValues(alpha: 0.4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Nomor atom
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  'No. Atom: ${el.atomicNumber}',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Simbol besar
              Text(
                el.symbol,
                style: GoogleFonts.nunito(
                  fontSize: 72,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                  height: 1,
                ),
              ),
              // Nama
              Text(
                el.name,
                style: GoogleFonts.nunito(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              // Info rows
              _infoRow('Golongan', el.group),
              _infoRow('Massa Atom', '${el.atomicMass} u'),
              const SizedBox(height: 20),
              // Tombol tutup
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text('Tutup',
                      style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.nunito(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              )),
          Text(value,
              style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              )),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Cari elemen... (nama/simbol)',
              hintStyle: GoogleFonts.nunito(color: Colors.grey),
              prefixIcon:
                  const Icon(Icons.search, color: AppColors.primary),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Filter chips golongan
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _groups.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final g = _groups[i];
              final isSelected = _selectedGroup == g;
              return GestureDetector(
                onTap: () => setState(() => _selectedGroup = g),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    g,
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        // Legend warna golongan
        if (_selectedGroup == 'Semua') ...[
          _buildLegend(),
          const SizedBox(height: 8),
        ],

        // Grid elemen
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🔍', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 8),
                      Text('Elemen tidak ditemukan',
                          style: GoogleFonts.nunito(
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => ElementCard(
                    element: filtered[i],
                    onTap: () => _showElementDetail(filtered[i]),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildLegend() {
    final legendItems = [
      ('Non-Logam', AppColors.nonLogam),
      ('Logam Alkali', AppColors.logamAlkali),
      ('Alkali Tanah', AppColors.logamAlkaliTanah),
      ('Logam Transisi', AppColors.logamTransisi),
      ('Halogen', AppColors.halogen),
      ('Gas Mulia', AppColors.gasMuslia),
      ('Metaloid', AppColors.metaloid),
      ('Logam Lain', AppColors.logamLain),
    ];

    return SizedBox(
      height: 28,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: legendItems.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: legendItems[i].$2,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              legendItems[i].$1,
              style: GoogleFonts.nunito(fontSize: 11, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}