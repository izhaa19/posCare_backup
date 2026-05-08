# PosCare Flutter

Aplikasi Posyandu untuk Orang Tua - versi Flutter

## Migrasi dari Android Native

Project ini adalah hasil migrasi dari Android Native (Java) ke Flutter. Semua fitur dan struktur file dipertahankan dengan nama yang sama untuk memudahkan pemahaman.

## Struktur Project

```
lib/
├── main.dart                          # Entry point aplikasi
├── MainActivity.dart                  # Root widget
├── SplashActivity.dart               # Splash screen
├── ApiConfig.dart                    # Konfigurasi base URL
├── ApiService.dart                   # Semua endpoint API
├── network/
│   └── RetrofitClient.dart          # Dio client (pengganti Retrofit)
├── utils/
│   ├── SessionManager.dart          # SharedPreferences manager
│   ├── ImageUtils.dart              # Helper untuk image processing
│   └── DateUtils.dart               # Helper untuk format tanggal
├── login/
│   ├── LoginActivity.dart
│   ├── RegisterActivity.dart
│   ├── ResetPasswordActivity.dart
│   ├── SetNewPasswordActivity.dart
│   ├── UserModel.dart
│   ├── UserResponse.dart
│   └── GenericResponse.dart
├── home/
│   └── HomeActivity.dart            # Container dengan BottomNavigationBar
├── Fitur_HalamanUtama/
│   └── ParentDashboardFragment.dart # Dashboard dengan pie chart & search
├── Fitur_DataBalita/
│   ├── DataAnakFragment.dart        # List balita dengan CRUD
│   ├── ChildAdapter.dart            # Item card balita
│   ├── ChildDetailActivity.dart     # Detail + grafik KMS
│   ├── HistoryAdapter.dart          # Horizontal history card
│   ├── ChildModel.dart
│   ├── ChildListResponse.dart
│   ├── ChildDetailResponse.dart
│   ├── PengukuranHistory.dart
│   ├── PengukuranHistoryResponse.dart
│   ├── PertumbuhanStandardData.dart
│   └── PertumbuhanStandardResponse.dart
├── Fitur_Imunisasi/
│   ├── VaccineHistoryFragment.dart
│   ├── VaccineHistoryAdapter.dart
│   ├── VaccineHistoryResponse.dart
│   ├── VaccineItem.dart
│   ├── AllVaccinesResponse.dart
│   ├── NextVaccine.dart
│   └── GenericCountResponse.dart
├── Fitur_Edukasi/
│   ├── EdukasiFragment.dart
│   ├── EdukasiAdapter.dart
│   ├── EdukasiDetailActivity.dart   # WebView untuk artikel
│   ├── EdukasiModel.dart
│   ├── EdukasiDetailModel.dart
│   ├── EdukasiListResponse.dart
│   └── EdukasiDetailResponse.dart
├── Fitur_Jadwal/
│   ├── ScheduleFragment.dart
│   ├── ScheduleAdapter.dart
│   ├── ScheduleModel.dart
│   └── ScheduleListResponse.dart
└── Fitur_Profil/
    ├── ProfileFragment.dart
    ├── EditProfileActivity.dart
    └── (menggunakan model dari login/)
```

## Dependencies

- **dio**: HTTP client (pengganti Retrofit)
- **shared_preferences**: Local storage (pengganti SharedPreferences Android)
- **cached_network_image**: Image caching (pengganti Glide)
- **fl_chart**: Grafik KMS dan pie chart (pengganti MPAndroidChart)
- **image_picker**: Pilih gambar dari galeri
- **url_launcher**: Buka URL eksternal (YouTube, TikTok)
- **webview_flutter**: Tampilkan artikel web
- **intl**: Format tanggal dan angka
- **provider**: State management (optional, belum dipakai)

## Setup & Run

1. Install dependencies:
```bash
flutter pub get
```

2. Run di emulator/device:
```bash
flutter run
```

3. Build APK:
```bash
flutter build apk --release
```

## Perbedaan dengan Android Native

### 1. UI & Logic dalam 1 File
- **Native**: `LoginActivity.java` + `activity_login.xml`
- **Flutter**: `LoginActivity.dart` (semua dalam satu file)

### 2. HTTP Client
- **Native**: Retrofit + OkHttp
- **Flutter**: Dio

### 3. Image Loading
- **Native**: Glide
- **Flutter**: cached_network_image

### 4. Charts
- **Native**: MPAndroidChart
- **Flutter**: fl_chart

### 5. Navigation
- **Native**: Intent + FragmentTransaction
- **Flutter**: Navigator.push() + IndexedStack

### 6. State Management
- **Native**: Manual dengan findViewById()
- **Flutter**: setState() atau Provider

## API Endpoint

Base URL: `https://poscare.pbltifnganjuk.com/api/`

Semua endpoint sama dengan versi native. Tidak ada perubahan di backend.

## Fitur Utama

1. **Login & Register** dengan validasi realtime
2. **Dashboard** dengan:
   - Pie chart status gizi
   - Progress imunisasi
   - Search balita
   - Jadwal posyandu (horizontal scroll)
3. **Data Balita**:
   - List dengan CRUD (edit nama, hapus)
   - Detail dengan grafik KMS (BB/U dan TB/U)
   - Riwayat pengukuran (horizontal scroll)
4. **Imunisasi**: Riwayat vaksin yang sudah diberikan
5. **Edukasi**: Artikel, video YouTube, TikTok
6. **Profil**: Edit profil + upload foto

## Catatan Migrasi

- Nama file dan struktur folder dipertahankan sama dengan native
- Semua model response menggunakan nama field yang sama
- Session management tetap menggunakan key yang sama
- Auto-logout detection tetap berfungsi
- Validasi form sama persis dengan native

## Known Issues

- Grafik KMS menggunakan interpolasi linear (sama dengan native)
- WebView untuk artikel memerlukan JavaScript enabled
- Image picker memerlukan permission di Android 13+

## Next Steps

Jika ingin memisahkan logic dan UI lebih ketat:
1. Buat ViewModel/Provider untuk setiap screen
2. Pindahkan API call ke repository pattern
3. Gunakan BLoC atau Riverpod untuk state management yang lebih kompleks
