import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/app_colors.dart';
import 'periodic_screen.dart';
import 'mixing_screen.dart';
import 'dictionary_screen.dart';
import 'scan_screen.dart'; // ← TAMBAHAN

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  List<String> _unlockedIds = [];

  late final List<Widget> _staticPages;

  @override
  void initState() {
    super.initState();
    _staticPages = [
      const PeriodicScreen(),
      MixingScreen(
        onCompoundUnlocked: (id) {
          if (!_unlockedIds.contains(id)) {
            setState(() => _unlockedIds = [..._unlockedIds, id]);
          }
        },
      ),
      const ScanScreen(), // ← TAMBAHAN
    ];
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<String>>(
      stream: _firestoreService.getUnlockedCompounds(),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != _unlockedIds) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _unlockedIds = snapshot.data!);
          });
        }

        final pages = [
          ..._staticPages,
          CompoundDictionaryScreen(unlockedIds: _unlockedIds),
        ];

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            title: Text(
              'ZatSeru',
              style: GoogleFonts.nunito(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 22,
              ),
            ),
            actions: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '⚗️ ${_unlockedIds.length} senyawa',
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () async => await _authService.logout(),
              ),
            ],
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            selectedItemColor: AppColors.primary,
            unselectedItemColor: Colors.grey,
            selectedLabelStyle:
                GoogleFonts.nunito(fontWeight: FontWeight.w700),
            unselectedLabelStyle: GoogleFonts.nunito(),
            // Perlu type: fixed kalau item > 3
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view_rounded),
                label: 'Periodik',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.science_outlined),
                label: 'Lab Mixing',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.document_scanner_outlined), // ← TAMBAHAN
                label: 'Scan',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.menu_book_outlined),
                label: 'Kamus',
              ),
            ],
          ),
        );
      },
    );
  }
}