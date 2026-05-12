# ⚛️ ZatSeru

> **Kimia itu ZatSeru!** — Aplikasi belajar kimia interaktif untuk siswa.

---

## 📱 Tentang Aplikasi

**ZatSeru** adalah aplikasi Android berbasis Flutter yang dirancang untuk membantu siswa SMP dan SMA awal dalam mempelajari kimia dasar secara menyenangkan. Dengan maskot **Bohr si Elektron Ceria**, pengguna dapat mengeksplorasi tabel periodik, melakukan simulasi reaksi kimia (lab mixing), memindai objek sehari-hari untuk menemukan senyawa kimia, dan mengumpulkan koleksi senyawa yang berhasil ditemukan.

---

## ✨ Fitur Utama

### 🔬 Tabel Periodik Interaktif
- Menampilkan 24 elemen populer dengan warna per golongan
- Filter elemen berdasarkan golongan (Non-Logam, Halogen, Gas Mulia, dll.)
- Search elemen berdasarkan nama atau simbol
- Tap elemen untuk melihat detail: nomor atom, massa atom, dan golongan

### ⚗️ Lab Mixing
- Pilih 2 elemen dan masukkan massa (gram)
- Kalkulasi stoikiometri otomatis — menghitung mol dan pereaksi pembatas
- Feedback langsung dari maskot Bohr (berhasil / gagal / hampir)
- Senyawa yang berhasil dibuat otomatis tersimpan ke koleksi

### 🔍 Scan Objek (AI + YOLO)
- Foto objek sehari-hari menggunakan kamera atau galeri
- Deteksi objek secara otomatis menggunakan **YOLOv8** (pretrained COCO)
- Mapping hasil deteksi ke senyawa kimia yang terkandung dalam objek tersebut
- Menampilkan penjelasan mengapa objek → senyawa tersebut beserta confidence score
- Senyawa yang ditemukan lewat scan otomatis ter-unlock di Kamus Senyawa
- Permission kamera dan galeri diminta secara eksplisit sebelum akses

### 📖 Kamus Senyawa
- Koleksi senyawa terkunci (???) hingga ditemukan di Lab Mixing atau Scan Objek
- Progress bar jumlah senyawa yang sudah ditemukan
- Setiap senyawa yang unlock menampilkan: rumus kimia, wujud, deskripsi, dan fun fact
- Fitur catatan pribadi per senyawa (bisa diedit kapan saja)
- Reset koleksi jika semua senyawa sudah ditemukan

### 🔐 Autentikasi & Cloud
- Login dan registrasi dengan email & password
- Progress koleksi tersimpan di cloud — tidak hilang meski ganti HP

---

## 🛠️ Tech Stack

| Teknologi | Kegunaan |
|---|---|
| Flutter / Dart | Framework utama (Android) |
| Firebase Auth | Login & registrasi pengguna |
| Cloud Firestore | Penyimpanan koleksi senyawa (CRUD) |
| Google Fonts | Font Nunito untuk tampilan yang ramah |
| Provider | State management |
| YOLOv8 (Ultralytics) | Deteksi objek pada fitur Scan |
| Python + Flask | Backend API untuk menjalankan model YOLO |
| OpenCV + NumPy | Pemrosesan gambar sebelum inferensi YOLO |

---

## 🗂️ Struktur Project

```
lib/
├── main.dart                  # Entry point & Firebase init
├── data/
│   ├── element_data.dart      # Data 24 elemen
│   └── compound_data.dart     # Data 5 senyawa
├── models/
│   ├── element_model.dart     # Model elemen
│   └── compound_model.dart    # Model senyawa
├── screens/
│   ├── splash_screen.dart     # Splash screen maskot Bohr
│   ├── login_screen.dart      # Halaman login
│   ├── register_screen.dart   # Halaman registrasi
│   ├── home_screen.dart       # Home + bottom navigation
│   ├── periodic_screen.dart   # Tabel periodik
│   ├── mixing_screen.dart     # Lab mixing
│   ├── scan_screen.dart       # Scan objek (YOLO)        ← BARU
│   └── dictionary_screen.dart # Kamus senyawa
├── services/
│   ├── auth_service.dart      # Logika Firebase Auth
│   ├── firestore_service.dart # Logika CRUD Firestore
│   └── scan_service.dart      # HTTP client ke Flask API ← BARU
├── utils/
│   └── app_colors.dart        # Warna tema & golongan elemen
└── widgets/
    └── element_card.dart      # Kartu elemen di tabel periodik

zatseru_backend/               # Backend terpisah (Python)  ← BARU
├── app.py                     # Flask API + YOLOv8 inference
└── requirements.txt           # Dependencies Python
```

---

## 🧪 Senyawa yang Tersedia

| Senyawa | Rumus | Elemen | Bisa Ditemukan Via |
|---|---|---|---|
| Air | H₂O | H + O | Lab Mixing, Scan (botol, gelas, tanaman) |
| Garam Dapur | NaCl | Na + Cl | Lab Mixing, Scan (makanan, peralatan dapur) |
| Karbon Dioksida | CO₂ | C + O | Lab Mixing, Scan (orang, hewan, kendaraan) |
| Amonia | NH₃ | N + H | Lab Mixing, Scan (orang, hewan) |
| Asam Klorida | HCl | H + Cl | Lab Mixing, Scan (sikat gigi, produk kebersihan) |

---

## 🚀 Cara Menjalankan

### Flutter App

1. **Clone repository**
   ```bash
   git clone https://github.com/username/zatseru.git
   cd zatseru
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup Firebase**
   ```bash
   npm install -g firebase-tools
   firebase login
   flutter pub global activate flutterfire_cli
   flutterfire configure
   ```

4. **Jalankan aplikasi**
   ```bash
   flutter run
   ```

### Flask API (Fitur Scan)

1. **Masuk ke folder backend**
   ```bash
   cd zatseru_backend
   ```

2. **Install dependencies Python**
   ```bash
   pip install -r requirements.txt
   ```

3. **Jalankan server**
   ```bash
   python app.py
   ```
   Server berjalan di `http://0.0.0.0:5000`

4. **Konfigurasi IP di `scan_service.dart`**
   ```dart
   // Ganti dengan IP laptop di jaringan WiFi yang sama
   static const String _baseUrl = 'http://192.168.x.x:5000';
   ```
   > HP dan laptop harus terhubung ke WiFi yang sama

---

## 📋 Implementasi CRUD

| Operasi | Lokasi | Keterangan |
|---|---|---|
| **Create** | Lab Mixing, Scan Objek | Menyimpan senyawa baru yang berhasil ditemukan ke Firestore |
| **Read** | Kamus Senyawa | Membaca daftar senyawa yang sudah di-unlock dari Firestore |
| **Update** | Kamus Senyawa | Mengedit catatan pribadi pada kartu senyawa |
| **Delete** | Kamus Senyawa | Menghapus seluruh koleksi (reset) setelah semua senyawa ditemukan |

---

## 👨‍💻 Dikembangkan Sebagai

Mini Project mata kuliah **Pemrograman Perangkat Bergerak (PPB)**  
Menggunakan Flutter + Firebase sebagai implementasi fitur autentikasi dan database cloud, serta YOLOv8 + Flask sebagai implementasi fitur AI object detection.

---

*ZatSeru — Kimia itu memang zatseru!*