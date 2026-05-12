from flask import Flask, request, jsonify
from ultralytics import YOLO
import base64
import numpy as np
import cv2

app = Flask(__name__)

# Load YOLOv8 pretrained model (download otomatis saat pertama kali)
model = YOLO('yolov8n.pt')

# ================================================================
# MAPPING: label COCO → senyawa ZatSeru
# ================================================================
OBJECT_TO_COMPOUNDS = {
    # Air / minuman
    'bottle':       ['h2o'],
    'cup':          ['h2o'],
    'wine glass':   ['h2o'],

    # Makanan → CO2, H2O, NaCl
    'banana':       ['co2', 'h2o'],
    'apple':        ['h2o', 'co2'],
    'orange':       ['h2o', 'co2'],
    'sandwich':     ['nacl', 'h2o'],
    'pizza':        ['nacl', 'co2'],
    'cake':         ['co2', 'h2o', 'nacl'],
    'donut':        ['co2', 'h2o'],
    'carrot':       ['h2o', 'co2'],
    'broccoli':     ['h2o', 'co2'],
    'hot dog':      ['nacl', 'h2o'],

    # Dapur → garam, air
    'bowl':         ['nacl', 'h2o'],
    'spoon':        ['nacl'],
    'fork':         ['nacl'],
    'knife':        ['nacl'],

    # Manusia / hewan → CO2 (bernafas), NH3
    'person':       ['co2', 'nh3'],
    'cat':          ['co2', 'nh3'],
    'dog':          ['co2', 'nh3'],
    'bird':         ['co2'],
    'horse':        ['co2', 'nh3'],
    'cow':          ['co2', 'nh3'],

    # Kendaraan → CO2 (emisi)
    'car':          ['co2'],
    'truck':        ['co2'],
    'bus':          ['co2'],
    'motorcycle':   ['co2'],
    'bicycle':      ['co2'],
    'airplane':     ['co2'],

    # Tanaman / alam → CO2, H2O
    'potted plant': ['h2o', 'co2'],
    'vase':         ['h2o'],

    # Kebersihan → HCl, NaCl
    'toothbrush':   ['hcl', 'nacl'],
    'sink':         ['h2o', 'hcl'],
    'toilet':       ['hcl', 'h2o'],

    # Elektronik / furniture (nggak ada senyawa langsung, fallback)
    'cell phone':   [],
    'laptop':       [],
    'chair':        [],
    'couch':        [],
    'bed':          [],
    'tv':           [],
    'book':         [],
}

# ================================================================
# Info lengkap senyawa (sesuai compound_data.dart)
# ================================================================
COMPOUND_INFO = {
    'h2o': {
        'id': 'h2o',
        'name': 'Air',
        'formula': 'H₂O',
        'description': 'Senyawa paling penting di bumi. Terbentuk dari 2 atom Hidrogen dan 1 atom Oksigen.',
        'wujud': 'Cair',
        'funFact': 'Air adalah satu-satunya zat yang bisa ada dalam 3 wujud (padat, cair, gas) pada suhu normal di bumi!',
    },
    'nacl': {
        'id': 'nacl',
        'name': 'Garam Dapur',
        'formula': 'NaCl',
        'description': 'Garam yang kamu pakai sehari-hari di dapur! Terbentuk dari Natrium dan Klorin.',
        'wujud': 'Padat',
        'funFact': 'Garam dapur dulu pernah dipakai sebagai mata uang di zaman Romawi — dari sinilah kata "salary" berasal!',
    },
    'co2': {
        'id': 'co2',
        'name': 'Karbon Dioksida',
        'formula': 'CO₂',
        'description': 'Gas yang kamu hembuskan saat bernafas. Terbentuk dari 1 atom Karbon dan 2 atom Oksigen.',
        'wujud': 'Gas',
        'funFact': 'CO₂ yang kamu embuskan dalam sehari bisa mengisi sekitar 200 balon ulang tahun!',
    },
    'nh3': {
        'id': 'nh3',
        'name': 'Amonia',
        'formula': 'NH₃',
        'description': 'Gas berbau tajam yang terbentuk dari Nitrogen dan Hidrogen. Dipakai untuk pupuk.',
        'wujud': 'Gas',
        'funFact': 'Amonia adalah bahan baku pupuk yang memberi makan lebih dari separuh populasi dunia!',
    },
    'hcl': {
        'id': 'hcl',
        'name': 'Asam Klorida',
        'formula': 'HCl',
        'description': 'Asam kuat yang terbentuk dari Hidrogen dan Klorin. Ada di dalam lambung kamu!',
        'wujud': 'Gas/Larutan',
        'funFact': 'Lambung kamu memproduksi HCl untuk mencerna makanan — tapi kok lambungnya nggak bocor? Karena ada lapisan lendir pelindung!',
    },
}

# ================================================================
# Teks penjelasan kenapa objek → senyawa itu
# ================================================================
OBJECT_COMPOUND_REASON = {
    ('bottle', 'h2o'):    'Botol biasanya berisi air minum — H₂O!',
    ('cup', 'h2o'):       'Gelas berisi minuman yang sebagian besar adalah air.',
    ('person', 'co2'):    'Manusia menghasilkan CO₂ setiap kali bernafas.',
    ('person', 'nh3'):    'Amonia (NH₃) adalah produk sampingan metabolisme tubuh manusia.',
    ('car', 'co2'):       'Kendaraan bermotor menghasilkan gas CO₂ dari pembakaran bahan bakar.',
    ('banana', 'co2'):    'Buah-buahan menghasilkan CO₂ dalam proses respirasi seluler.',
    ('banana', 'h2o'):    'Kandungan air dalam buah pisang mencapai sekitar 75%.',
    ('apple', 'h2o'):     'Apel mengandung sekitar 85% air.',
    ('apple', 'co2'):     'Buah-buahan bernapas dan melepas CO₂.',
    ('sandwich', 'nacl'): 'Makanan olahan seperti sandwich biasanya mengandung garam (NaCl).',
    ('pizza', 'nacl'):    'Pizza mengandung garam dalam adonan dan saus-nya.',
    ('dog', 'co2'):       'Hewan juga bernafas dan menghasilkan CO₂.',
    ('dog', 'nh3'):       'NH₃ hadir dalam sistem metabolisme hewan mamalia.',
    ('toothbrush', 'hcl'): 'Beberapa produk kebersihan gigi mengandung senyawa asam seperti HCl dalam jumlah kecil.',
    ('potted plant', 'co2'): 'Tanaman menyerap CO₂ untuk proses fotosintesis.',
    ('potted plant', 'h2o'): 'Tanaman membutuhkan air (H₂O) untuk bertahan hidup.',
}


def get_reason(obj_label, compound_id):
    key = (obj_label, compound_id)
    if key in OBJECT_COMPOUND_REASON:
        return OBJECT_COMPOUND_REASON[key]
    # Fallback generik
    compound = COMPOUND_INFO.get(compound_id, {})
    return f'{compound.get("name", compound_id)} ditemukan dalam/pada objek ini.'


@app.route('/scan', methods=['POST'])
def scan():
    """
    Endpoint utama: terima gambar base64, jalankan YOLO, return senyawa.

    Request body (JSON):
    {
        "image": "<base64 string>"
    }

    Response (JSON):
    {
        "detectedObjects": [...],
        "compounds": [
            {
                "id": "h2o",
                "name": "Air",
                "formula": "H₂O",
                "description": "...",
                "wujud": "Cair",
                "funFact": "...",
                "foundVia": "bottle",
                "reason": "Botol biasanya berisi air minum — H₂O!"
            }
        ]
    }
    """
    try:
        data = request.get_json()
        if not data or 'image' not in data:
            return jsonify({'error': 'Field "image" (base64) wajib ada'}), 400

        # Decode base64 → numpy array
        img_bytes = base64.b64decode(data['image'])
        img_array = np.frombuffer(img_bytes, dtype=np.uint8)
        img = cv2.imdecode(img_array, cv2.IMREAD_COLOR)

        if img is None:
            return jsonify({'error': 'Gambar tidak valid'}), 400

        # Jalankan YOLO
        results = model(img, conf=0.4)  # confidence threshold 40%

        detected_objects = []
        found_compound_ids = set()
        compounds_result = []

        for result in results:
            for box in result.boxes:
                label = model.names[int(box.cls[0])]
                confidence = float(box.conf[0])

                if label not in detected_objects:
                    detected_objects.append(label)

                # Mapping ke senyawa
                compound_ids = OBJECT_TO_COMPOUNDS.get(label, [])
                for cid in compound_ids:
                    if cid not in found_compound_ids:
                        found_compound_ids.add(cid)
                        info = COMPOUND_INFO.get(cid, {})
                        compounds_result.append({
                            **info,
                            'foundVia': label,
                            'confidence': round(confidence, 2),
                            'reason': get_reason(label, cid),
                        })

        return jsonify({
            'detectedObjects': detected_objects,
            'compounds': compounds_result,
        })

    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'ok', 'message': 'ZatSeru YOLO API berjalan!'})


if __name__ == '__main__':
    # Jalankan di 0.0.0.0 supaya bisa diakses dari emulator/HP
    app.run(host='0.0.0.0', port=5000, debug=True)