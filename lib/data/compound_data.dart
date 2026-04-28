import '../models/compound_model.dart';

final List<CompoundModel> compoundList = [
  CompoundModel(
    id: 'h2o',
    name: 'Air',
    formula: 'H₂O',
    description: 'Senyawa paling penting di bumi. Terbentuk dari 2 atom Hidrogen dan 1 atom Oksigen.',
    wujud: 'Cair',
    funFact: 'Air adalah satu-satunya zat yang bisa ada dalam 3 wujud (padat, cair, gas) pada suhu normal di bumi!',
    composition: {'H': 2, 'O': 1},
  ),
  CompoundModel(
    id: 'nacl',
    name: 'Garam Dapur',
    formula: 'NaCl',
    description: 'Garam yang kamu pakai sehari-hari di dapur! Terbentuk dari Natrium dan Klorin.',
    wujud: 'Padat',
    funFact: 'Garam dapur dulu pernah dipakai sebagai mata uang di zaman Romawi — dari sinilah kata "salary" berasal!',
    composition: {'Na': 1, 'Cl': 1},
  ),
  CompoundModel(
    id: 'co2',
    name: 'Karbon Dioksida',
    formula: 'CO₂',
    description: 'Gas yang kamu hembuskan saat bernafas. Terbentuk dari 1 atom Karbon dan 2 atom Oksigen.',
    wujud: 'Gas',
    funFact: 'CO₂ yang kamu embuskan dalam sehari bisa mengisi sekitar 200 balon ulang tahun!',
    composition: {'C': 1, 'O': 2},
  ),
  CompoundModel(
    id: 'nh3',
    name: 'Amonia',
    formula: 'NH₃',
    description: 'Gas berbau tajam yang terbentuk dari Nitrogen dan Hidrogen. Dipakai untuk pupuk.',
    wujud: 'Gas',
    funFact: 'Amonia adalah bahan baku pupuk yang memberi makan lebih dari separuh populasi dunia!',
    composition: {'N': 1, 'H': 3},
  ),
  CompoundModel(
    id: 'hcl',
    name: 'Asam Klorida',
    formula: 'HCl',
    description: 'Asam kuat yang terbentuk dari Hidrogen dan Klorin. Ada di dalam lambung kamu!',
    wujud: 'Gas/Larutan',
    funFact: 'Lambung kamu memproduksi HCl untuk mencerna makanan — tapi kok lambungnya nggak bocor? Karena ada lapisan lendir pelindung!',
    composition: {'H': 1, 'Cl': 1},
  ),
];