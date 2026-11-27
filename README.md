# Toko Kita (Flutter Frontend)

Aplikasi mobile **Toko Kita** adalah **frontend Flutter** untuk manajemen data produk yang terhubung ke **backend CodeIgniter** melalui **REST API** (HTTP + JSON).

Seluruh proses autentikasi dan pengelolaan data produk di aplikasi ini tidak mengakses database secara langsung, melainkan berkomunikasi dengan server backend melalui HTTP request menggunakan package `http` dan autentikasi berbasis **Bearer Token**.

---
## Tampilan 
<img width="720" height="1600" alt="WhatsApp Image 2026-11-28 at 00 52 27 (3)" src="https://github.com/user-attachments/assets/5f1f7fe6-26ac-45fd-b9f2-6e83273f6327" />
<img width="720" height="1600" alt="WhatsApp Image 2026-11-28 at 00 52 28" src="https://github.com/user-attachments/assets/7116511e-0298-487c-ad0a-2d1a4be88f67" />
<img width="720" height="1600" alt="WhatsApp Image 2026-11-28 at 00 52 27" src="https://github.com/user-attachments/assets/98c5cf29-7775-4dbc-9921-cbe0d6551468" />
<img width="720" height="1600" alt="WhatsApp Image 2026-11-28 at 00 52 27 (1)" src="https://github.com/user-attachments/assets/a05cc3f4-beeb-4b19-aa0a-ee000273c8e5" />
<img width="720" height="1600" alt="WhatsApp Image 2026-11-28 at 00 52 27 (2)" src="https://github.com/user-attachments/assets/6bdabff4-523b-42d7-866d-710aac43ba42" />


## Fitur Utama

- **Autentikasi Pengguna**
  - Registrasi akun baru (`POST /registrasi`)
  - Login & penyimpanan sesi lokal (`token` dan `userID` via `shared_preferences`)
  - Logout & hapus sesi lokal
- **Manajemen Produk (CRUD)**
  - Menampilkan daftar produk
  - Melihat detail produk
  - Menambah produk baru
  - Mengubah data produk
  - Menghapus produk

---

## Arsitektur & Struktur Folder

```text
lib/
├── main.dart                     # Entry point & pengecekan status login (token)
├── bloc/                         # Pemanggil API & parsing response JSON
│   ├── login_bloc.dart
│   ├── logout_bloc.dart
│   ├── produk_bloc.dart
│   └── registrasi_bloc.dart
├── helpers/                      # HTTP client, exception, URL API, & sesi user
│   ├── api.dart                  # Wrapper GET, POST, PUT, DELETE + Bearer Token
│   ├── api_exception.dart        # Penanganan HTTP error (400, 401/403, 404, 422, 500)
│   ├── api_url.dart              # Konfigurasi baseUrl & daftar endpoint API
│   └── user_info.dart            # Penyimpanan token & userID di SharedPreferences
├── model/                        # Model data JSON
│   ├── login.dart
│   ├── produk.dart
│   └── registrasi.dart
├── ui/                           # Halaman antarmuka pengguna
│   ├── login_page.dart
│   ├── produk_detail.dart
│   ├── produk_form.dart
│   ├── produk_page.dart
│   └── registrasi_page.dart
└── widget/                       # Komponen dialog reusable
    ├── success_dialog.dart
    └── warning_dialog.dart
```

---

## Koneksi Frontend ke Backend (REST API)

Konfigurasi alamat server backend berada di `lib/helpers/api_url.dart`:

```dart
static const String baseUrl = 'http://localhost:8082';
```

Setiap request dikirim melalui `lib/helpers/api.dart` dengan header:
- `Accept: application/json`
- `Content-Type: application/json` (untuk `POST` dan `PUT`)
- `Authorization: Bearer <token>` (otomatis ditambahkan jika token sudah tersimpan)

### Daftar Endpoint yang Digunakan

| Fitur | Method | Endpoint |
| :--- | :--- | :--- |
| Registrasi | `POST` | `/registrasi` |
| Login | `POST` | `/login` |
| List Produk | `GET` | `/produk` |
| Detail Produk | `GET` | `/produk/{id}` |
| Tambah Produk | `POST` | `/produk` |
| Update Produk | `PUT` | `/produk/{id}` |
| Hapus Produk | `DELETE` | `/produk/{id}` |

---

## Cara Menjalankan Project

### 1. Prasyarat
- Flutter SDK (`sdk: ^3.13.5`)
- Backend API CodeIgniter sudah berjalan (misalnya di `http://127.0.0.1:8082`)

### 2. Install Dependensi
```powershell
flutter pub get
```

### 3. Jalankan Backend CodeIgniter
Di folder project backend CodeIgniter, jalankan server (contoh di port `8082` agar tidak bentrok dengan service lain):
```powershell
php spark serve --host 127.0.0.1 --port 8082
```

### 4. Sesuaikan Target Perangkat

- **HP Fisik via Kabel USB (`adb reverse`) — konfigurasi default saat ini**
  1. Pastikan `baseUrl` di `lib/helpers/api_url.dart` adalah `http://localhost:8082`.
  2. Aktifkan port forwarding ADB:
     ```powershell
     adb reverse tcp:8082 tcp:8082
     ```
  3. Jalankan aplikasi:
     ```powershell
     flutter run
     ```

- **Android Emulator**
  - Ubah `baseUrl` di `lib/helpers/api_url.dart` menjadi `http://10.0.2.2:<port_backend>`.

- **HP Fisik via Wi-Fi (Tanpa Kabel USB)**
  - Pastikan HP dan komputer berada di jaringan Wi-Fi yang sama, lalu ubah `baseUrl` di `lib/helpers/api_url.dart` ke IP LAN komputer, misalnya `http://<IP_KOMPUTER>:<port_backend>`.

---

## Dependensi Utama

- `http: ^1.6.0` — Komunikasi HTTP dengan REST API backend
- `shared_preferences: ^2.5.6` — Penyimpanan token autentikasi & `userID` secara lokal
- `cupertino_icons: ^1.0.8` — Ikon bergaya iOS
