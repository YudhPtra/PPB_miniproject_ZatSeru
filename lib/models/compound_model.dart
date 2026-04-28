class CompoundModel {
  final String id;
  final String name;
  final String formula;
  final String description;
  final String wujud; // padat, cair, gas
  final String funFact;
  // Elemen yang dibutuhkan: key = simbol elemen, value = jumlah mol
  final Map<String, double> composition;

  const CompoundModel({
    required this.id,
    required this.name,
    required this.formula,
    required this.description,
    required this.wujud,
    required this.funFact,
    required this.composition,
  });
}