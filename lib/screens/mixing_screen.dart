import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/compound_data.dart';
import '../data/element_data.dart';
import '../models/compound_model.dart';
import '../models/element_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_colors.dart';

class MixingScreen extends StatefulWidget {
  final void Function(String compoundId)? onCompoundUnlocked;

  const MixingScreen({super.key, this.onCompoundUnlocked});

  @override
  State<MixingScreen> createState() => _MixingScreenState();
}

class _MixingScreenState extends State<MixingScreen>
    with TickerProviderStateMixin {
  // --- State ---
  ElementModel? _elementA;
  ElementModel? _elementB;
  final TextEditingController _massACtrl = TextEditingController();
  final TextEditingController _massBCtrl = TextEditingController();

  _BohrMood _bohrMood = _BohrMood.idle;
  _MixResult? _result;
  bool _isLoading = false;

  // --- Animation ---
  late final AnimationController _bohrAnimCtrl;
  late final AnimationController _resultAnimCtrl;
  late final Animation<double> _bohrBounce;
  late final Animation<double> _resultFade;
  late final Animation<Offset> _resultSlide;

  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();

    _bohrAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _bohrBounce = Tween<double>(begin: 0, end: -12).animate(
      CurvedAnimation(parent: _bohrAnimCtrl, curve: Curves.easeInOut),
    );

    _resultAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _resultFade = CurvedAnimation(
      parent: _resultAnimCtrl,
      curve: Curves.easeOut,
    );

    _resultSlide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _resultAnimCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _bohrAnimCtrl.dispose();
    _resultAnimCtrl.dispose();
    _massACtrl.dispose();
    _massBCtrl.dispose();
    super.dispose();
  }

  // --- Logic ---
  CompoundModel? _findCompound(String symA, String symB) {
    for (final c in compoundList) {
      final keys = c.composition.keys.toSet();
      if (keys.contains(symA) && keys.contains(symB) && keys.length == 2) {
        return c;
      }
    }
    return null;
  }

  void _doMix() async {
    if (_elementA == null || _elementB == null) {
      _showSnack('Pilih dua elemen dulu ya! 🧪');
      return;
    }
    if (_elementA!.symbol == _elementB!.symbol) {
      _showSnack('Pilih dua elemen yang berbeda!');
      return;
    }
    final massA = double.tryParse(_massACtrl.text);
    final massB = double.tryParse(_massBCtrl.text);
    if (massA == null || massB == null || massA <= 0 || massB <= 0) {
      _showSnack('Masukkan massa yang valid (angka > 0)');
      return;
    }

    setState(() {
      _isLoading = true;
      _result = null;
    });
    _resultAnimCtrl.reset();

    await Future.delayed(const Duration(milliseconds: 800));

    final compound = _findCompound(_elementA!.symbol, _elementB!.symbol);

    if (compound == null) {
      setState(() {
        _bohrMood = _BohrMood.sad;
        _result = _MixResult.invalid(elementA: _elementA!, elementB: _elementB!);
        _isLoading = false;
      });
      _resultAnimCtrl.forward();
      return;
    }

    // Perhitungan Stoikiometri
    final molA = massA / _elementA!.atomicMass;
    final molB = massB / _elementB!.atomicMass;
    final ratioA = compound.composition[_elementA!.symbol]!;
    final ratioB = compound.composition[_elementB!.symbol]!;

    final molNeededA = (molB / ratioB) * ratioA;
    final String limitingReagent;
    final double molProduct;

    if (molA < molNeededA) {
      limitingReagent = _elementA!.name;
      molProduct = molA / ratioA;
    } else {
      limitingReagent = _elementB!.name;
      molProduct = molB / ratioB;
    }

    final massProduct = molProduct *
        compound.composition.entries.fold<double>(0, (sum, entry) {
          final el = elementList.firstWhere((e) => e.symbol == entry.key);
          return sum + (el.atomicMass * entry.value);
        });

    try {
      await _firestoreService.unlockCompound(compound.id);
      widget.onCompoundUnlocked?.call(compound.id); // ← tambah ini
    } catch (_) {}

    setState(() {
      _bohrMood = _BohrMood.happy;
      _result = _MixResult.success(
        compound: compound,
        elementA: _elementA!,
        elementB: _elementB!,
        molA: molA,
        molB: molB,
        limitingReagent: limitingReagent,
        molProduct: molProduct,
        massProduct: massProduct,
      );
      _isLoading = false;
    });
    _resultAnimCtrl.forward();
  }

  void _resetLab() {
    setState(() {
      _elementA = null;
      _elementB = null;
      _massACtrl.clear();
      _massBCtrl.clear();
      _bohrMood = _BohrMood.idle;
      _result = null;
    });
    _resultAnimCtrl.reset();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.nunito()),
        backgroundColor: AppColors.primaryDark,
      ),
    );
  }

  // --- UI Build ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryLight,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildBohrMascot(),
            const SizedBox(height: 24),
            _buildInputCard(),
            const SizedBox(height: 24),
            if (_isLoading) _buildLoadingIndicator(),
            if (_result != null && !_isLoading) _buildResultCard(),
            if (_result == null && !_isLoading) _buildMixButton(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildBohrMascot() {
    return AnimatedBuilder(
      animation: _bohrBounce,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _bohrBounce.value),
          child: child,
        );
      },
      child: Column(
        children: [
          Text(_bohrMood.emoji, style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  blurRadius: 10,
                )
              ],
            ),
            child: Text(
              _bohrMood.message,
              style: GoogleFonts.nunito(
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildElementPicker(isA: true),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Icon(Icons.add_circle_outline, color: AppColors.primary),
            ),
            _buildElementPicker(isA: false),
          ],
        ),
      ),
    );
  }

  Widget _buildElementPicker({required bool isA}) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<ElementModel>(
            initialValue: isA ? _elementA : _elementB,
            decoration: InputDecoration(
              labelText: isA ? 'Elemen A' : 'Elemen B',
              labelStyle: GoogleFonts.nunito(fontSize: 14),
              filled: true,
              fillColor: AppColors.primaryLight.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            items: elementList.map((el) {
              return DropdownMenuItem(
                value: el,
                child: Text("${el.symbol} - ${el.name}", 
                    style: GoogleFonts.nunito(fontSize: 14)),
              );
            }).toList(),
            onChanged: (val) => setState(() {
              if (isA) {
                _elementA = val;
              } else {
                _elementB = val;
              }
              _result = null;
            }),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: TextField(
            controller: isA ? _massACtrl : _massBCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Massa (g)',
              labelStyle: GoogleFonts.nunito(fontSize: 14),
              filled: true,
              fillColor: AppColors.primaryLight.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMixButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _doMix,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Text(
          'Campurkan! ⚗️',
          style: GoogleFonts.nunito(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Column(
      children: [
        const CircularProgressIndicator(color: AppColors.primary),
        const SizedBox(height: 12),
        Text('Mereaksikan...', style: GoogleFonts.nunito()),
      ],
    );
  }

  Widget _buildResultCard() {
    return FadeTransition(
      opacity: _resultFade,
      child: SlideTransition(
        position: _resultSlide,
        child: _result!.isSuccess 
          ? _buildSuccessView(_result!) 
          : _buildFailView(_result!),
      ),
    );
  }

  Widget _buildSuccessView(_MixResult r) {
    final c = r.compound!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        children: [
          Text('🎉 Reaksi Berhasil!', 
              style: GoogleFonts.nunito(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
          const Divider(height: 24),
          Text(c.formula, 
              style: GoogleFonts.nunito(fontSize: 48, fontWeight: FontWeight.w900, color: AppColors.primary)),
          Text(c.name, 
              style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _resultRow('Pereaksi Pembatas', r.limitingReagent!),
          _resultRow('Massa Produk', '${r.massProduct!.toStringAsFixed(2)} g'),
          const SizedBox(height: 12),
          Text(c.funFact, 
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(fontSize: 13, fontStyle: FontStyle.italic, color: Colors.grey[600])),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: _resetLab,
            icon: const Icon(Icons.refresh),
            label: Text('Reset Lab', style: GoogleFonts.nunito()),
          )
        ],
      ),
    );
  }

  Widget _buildFailView(_MixResult r) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        children: [
          const Text('😵', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text('Reaksi Gagal', 
              style: GoogleFonts.nunito(fontWeight: FontWeight.bold, color: Colors.red.shade700)),
          const SizedBox(height: 8),
          Text('${r.elementA.symbol} + ${r.elementB.symbol} tidak membentuk senyawa yang stabil.',
              textAlign: TextAlign.center, style: GoogleFonts.nunito()),
          TextButton(onPressed: _resetLab, child: Text('Coba Lagi', style: GoogleFonts.nunito())),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.nunito(color: Colors.grey[700])),
          Text(value, style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// --- Enum & Helper Classes ---
enum _BohrMood {
  idle('⚛️', 'Pilih elemen dan campurkan!'),
  happy('🥳', 'Berhasil! Senyawa baru ditemukan.'),
  sad('😢', 'Wah, elemennya tidak cocok...');

  final String emoji;
  final String message;
  const _BohrMood(this.emoji, this.message);
}

class _MixResult {
  final bool isSuccess;
  final CompoundModel? compound;
  final ElementModel elementA;
  final ElementModel elementB;
  final double? molA;
  final double? molB;
  final String? limitingReagent;
  final double? molProduct;
  final double? massProduct;

  _MixResult.success({
    required this.compound,
    required this.elementA,
    required this.elementB,
    required this.molA,
    required this.molB,
    required this.limitingReagent,
    required this.molProduct,
    required this.massProduct,
  }) : isSuccess = true;

  _MixResult.invalid({required this.elementA, required this.elementB})
      : isSuccess = false,
        compound = null,
        molA = null,
        molB = null,
        limitingReagent = null,
        molProduct = null,
        massProduct = null;
}