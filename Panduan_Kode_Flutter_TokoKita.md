# Panduan Kode Flutter TokoKita — Modul 4 dan Modul 5


## 1. Konfigurasi proyek

Nama package Flutter diasumsikan `tokokita`, sehingga import menggunakan `package:tokokita/...`.

Dependencies yang diperlukan (sudah ditambahkan pada proyek):
```bash
flutter pub add http
flutter pub add shared_preferences
flutter pub get
```

### Konfigurasi Android untuk akses HTTP lokal

Karena backend berjalan pada `http://localhost:8081`, gunakan alamat berikut jika menjalankan aplikasi pada **Android Emulator**:

```text
http://10.0.2.2:8081
```

Jika menggunakan HP Android fisik, ganti dengan IP LAN komputer yang menjalankan backend, misalnya `http://192.168.1.10:8081`.

Untuk Android, pastikan izin internet tersedia pada `android/app/src/main/AndroidManifest.xml`, di luar tag `<application>`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Jika backend lokal menggunakan HTTP (bukan HTTPS), pada tag `<application>` di file yang sama tambahkan:
```xml
android:usesCleartextTraffic="true"
```

## 2. Struktur folder

Buat struktur berikut di dalam `lib/`:

```text
lib/
├── main.dart
├── helpers/
│   ├── api.dart
│   ├── api_exception.dart
│   ├── api_url.dart
│   └── user_info.dart
├── model/
│   ├── login.dart
│   ├── registrasi.dart
│   └── produk.dart
├── bloc/
│   ├── registrasi_bloc.dart
│   ├── login_bloc.dart
│   ├── logout_bloc.dart
│   └── produk_bloc.dart
├── ui/
│   ├── registrasi_page.dart
│   ├── login_page.dart
│   ├── produk_page.dart
│   ├── produk_form.dart
│   └── produk_detail.dart
└── widget/
    ├── success_dialog.dart
    └── warning_dialog.dart
```

---

# 3. Model

## `lib/model/login.dart`

```dart
class Login {
  int? code;
  bool? status;
  String? token;
  int? userID;
  String? userEmail;

  Login({
    this.code,
    this.status,
    this.token,
    this.userID,
    this.userEmail,
  });

  factory Login.fromJson(Map<String, dynamic> obj) {
    final data = obj['data'] as Map<String, dynamic>? ?? {};
    final user = data['user'] as Map<String, dynamic>? ?? {};

    return Login(
      code: obj['code'] as int?,
      status: obj['status'] as bool?,
      token: data['token']?.toString(),
      userID: user['id'] is int
          ? user['id'] as int
          : int.tryParse(user['id']?.toString() ?? ''),
      userEmail: user['email']?.toString(),
    );
  }
}
```

## `lib/model/registrasi.dart`

```dart
class Registrasi {
  int? code;
  bool? status;
  dynamic data;

  Registrasi({
    this.code,
    this.status,
    this.data,
  });

  factory Registrasi.fromJson(Map<String, dynamic> obj) {
    return Registrasi(
      code: obj['code'] as int?,
      status: obj['status'] as bool?,
      data: obj['data'],
    );
  }
}
```

## `lib/model/produk.dart`

```dart
class Produk {
  int? id;
  String? kodeProduk;
  String? namaProduk;
  int? hargaProduk;

  Produk({
    this.id,
    this.kodeProduk,
    this.namaProduk,
    this.hargaProduk,
  });

  factory Produk.fromJson(Map<String, dynamic> obj) {
    return Produk(
      id: obj['id'] is int
          ? obj['id'] as int
          : int.tryParse(obj['id']?.toString() ?? ''),
      kodeProduk: obj['kode_produk']?.toString(),
      namaProduk: obj['nama_produk']?.toString(),
      hargaProduk: obj['harga'] is int
          ? obj['harga'] as int
          : int.tryParse(obj['harga']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kode_produk': kodeProduk,
      'nama_produk': namaProduk,
      'harga': hargaProduk,
    };
  }
}
```

---

# 4. Helpers

## `lib/helpers/user_info.dart`

Menyimpan token dan ID pengguna menggunakan `shared_preferences`.

```dart
import 'package:shared_preferences/shared_preferences.dart';

class UserInfo {
  Future<bool> setToken(String value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.setString('token', value);
  }

  Future<String?> getToken() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString('token');
  }

  Future<bool> setUserID(int value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.setInt('userID', value);
  }

  Future<int?> getUserID() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getInt('userID');
  }

  Future<void> logout() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.remove('token');
    await pref.remove('userID');
  }
}
```

## `lib/helpers/api_exception.dart`

```dart
class AppException implements Exception {
  final String? message;
  final String prefix;

  AppException([this.message, this.prefix = '']);

  @override
  String toString() => '$prefix${message ?? ''}';
}

class FetchDataException extends AppException {
  FetchDataException([String? message])
      : super(message, 'Error During Communication: ');
}

class BadRequestException extends AppException {
  BadRequestException([String? message])
      : super(message, 'Invalid Request: ');
}

class UnauthorisedException extends AppException {
  UnauthorisedException([String? message])
      : super(message, 'Unauthorised: ');
}

class UnprocessableEntityException extends AppException {
  UnprocessableEntityException([String? message])
      : super(message, 'Unprocessable Entity: ');
}

class InvalidInputException extends AppException {
  InvalidInputException([String? message])
      : super(message, 'Invalid Input: ');
}
```

## `lib/helpers/api_url.dart`

Endpoint disesuaikan dengan backend TokoKita yang sudah dibuat dan diuji:
- `POST /registrasi`
- `POST /login`
- `GET /produk`
- `POST /produk`
- `GET /produk/{id}`
- `PUT /produk/{id}`
- `DELETE /produk/{id}`

```dart
class ApiUrl {
  // Android Emulator mengakses localhost komputer melalui 10.0.2.2.
  static const String baseUrl = 'http://10.0.2.2:8081';

  static const String registrasi = '$baseUrl/registrasi';
  static const String login = '$baseUrl/login';
  static const String listProduk = '$baseUrl/produk';
  static const String createProduk = '$baseUrl/produk';

  static String showProduk(int id) => '$baseUrl/produk/$id';

  static String updateProduk(int id) => '$baseUrl/produk/$id';

  static String deleteProduk(int id) => '$baseUrl/produk/$id';
}
```

> Jika backend memiliki prefix tambahan (misalnya `/public`), sesuaikan `baseUrl` berdasarkan URL yang benar-benar berhasil dipanggil di Postman. Untuk konfigurasi backend proyek ini, port yang digunakan adalah `8081`.

## `lib/helpers/api.dart`

Helper request mendukung GET, POST, PUT, dan DELETE. Contoh modul menggunakan header Bearer Token untuk request API. Pada implementasi ini token dikirim jika tersedia; jika endpoint backend tidak memerlukan autentikasi, request tetap dapat dilakukan tanpa token.

```dart
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:tokokita/helpers/user_info.dart';
import 'package:tokokita/helpers/api_exception.dart';

class Api {
  Future<Map<String, String>> _headers() async {
    final token = await UserInfo().getToken();
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    }

    return headers;
  }

  Future<dynamic> get(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(const Duration(seconds: 20));
      return _returnResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection');
    } on HttpException catch (e) {
      throw FetchDataException(e.message);
    }
  }

  Future<dynamic> post(String url, Map<String, dynamic> data) async {
    try {
      final headers = await _headers();
      headers['Content-Type'] = 'application/json';

      final response = await http
          .post(
            Uri.parse(url),
            headers: headers,
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 20));

      return _returnResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection');
    } on HttpException catch (e) {
      throw FetchDataException(e.message);
    }
  }

  Future<dynamic> put(String url, Map<String, dynamic> data) async {
    try {
      final headers = await _headers();
      headers['Content-Type'] = 'application/json';

      final response = await http
          .put(
            Uri.parse(url),
            headers: headers,
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 20));

      return _returnResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection');
    } on HttpException catch (e) {
      throw FetchDataException(e.message);
    }
  }

  Future<dynamic> delete(String url) async {
    try {
      final response = await http
          .delete(Uri.parse(url), headers: await _headers())
          .timeout(const Duration(seconds: 20));
      return _returnResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection');
    } on HttpException catch (e) {
      throw FetchDataException(e.message);
    }
  }

  dynamic _returnResponse(http.Response response) {
    final code = response.statusCode;

    if (code >= 200 && code < 300) {
      return response;
    }

    final body = response.body;

    switch (code) {
      case 400:
        throw BadRequestException(body);
      case 401:
      case 403:
        throw UnauthorisedException(body);
      case 422:
        throw UnprocessableEntityException(body);
      case 404:
        throw FetchDataException('Data atau endpoint tidak ditemukan: $body');
      case 500:
      default:
        throw FetchDataException(
          'Server error. HTTP Status Code: $code. Response: $body',
        );
    }
  }
}
```

---

# 5. BLoC

## `lib/bloc/registrasi_bloc.dart`

```dart
import 'dart:convert';

import 'package:tokokita/helpers/api.dart';
import 'package:tokokita/helpers/api_url.dart';
import 'package:tokokita/model/registrasi.dart';

class RegistrasiBloc {
  static Future<Registrasi> registrasi({
    required String nama,
    required String email,
    required String password,
  }) async {
    final response = await Api().post(ApiUrl.registrasi, {
      'nama': nama,
      'email': email,
      'password': password,
    });

    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    final result = Registrasi.fromJson(jsonObj);

    if (result.status != true) {
      throw Exception(result.data?.toString() ?? 'Registrasi gagal');
    }

    return result;
  }
}
```

## `lib/bloc/login_bloc.dart`

```dart
import 'dart:convert';

import 'package:tokokita/helpers/api.dart';
import 'package:tokokita/helpers/api_url.dart';
import 'package:tokokita/model/login.dart';

class LoginBloc {
  static Future<Login> login({
    required String email,
    required String password,
  }) async {
    final response = await Api().post(ApiUrl.login, {
      'email': email,
      'password': password,
    });

    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    final result = Login.fromJson(jsonObj);

    if (result.status != true || result.token == null) {
      throw Exception('Email atau password tidak valid');
    }

    return result;
  }
}
```

## `lib/bloc/logout_bloc.dart`

```dart
import 'package:tokokita/helpers/user_info.dart';

class LogoutBloc {
  static Future<void> logout() async {
    await UserInfo().logout();
  }
}
```

## `lib/bloc/produk_bloc.dart`

```dart
import 'dart:convert';

import 'package:tokokita/helpers/api.dart';
import 'package:tokokita/helpers/api_url.dart';
import 'package:tokokita/model/produk.dart';

class ProdukBloc {
  static Future<List<Produk>> getProduks() async {
    final response = await Api().get(ApiUrl.listProduk);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;

    final data = jsonObj['data'];
    if (data is! List) {
      throw Exception('Format data produk dari server tidak sesuai');
    }

    return data
        .map((item) => Produk.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<bool> addProduk({required Produk produk}) async {
    final response = await Api().post(
      ApiUrl.createProduk,
      produk.toJson(),
    );

    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return jsonObj['status'] == true;
  }

  static Future<bool> updateProduk({required Produk produk}) async {
    if (produk.id == null) {
      throw Exception('ID produk untuk update tidak boleh kosong');
    }

    // Backend proyek ini menggunakan PUT /produk/{id}.
    final response = await Api().put(
      ApiUrl.updateProduk(produk.id!),
      produk.toJson(),
    );

    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return jsonObj['status'] == true;
  }

  static Future<bool> deleteProduk({required int id}) async {
    final response = await Api().delete(ApiUrl.deleteProduk(id));
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return jsonObj['status'] == true;
  }
}
```

---

# 6. Widget dialog

## `lib/widget/success_dialog.dart`

```dart
import 'package:flutter/material.dart';

class SuccessDialog extends StatelessWidget {
  final String description;
  final VoidCallback? okClick;

  const SuccessDialog({
    super.key,
    required this.description,
    this.okClick,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'SUKSES',
        style: TextStyle(
          color: Colors.green,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(description, textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            okClick?.call();
          },
          child: const Text('OK'),
        ),
      ],
    );
  }
}
```

## `lib/widget/warning_dialog.dart`

```dart
import 'package:flutter/material.dart';

class WarningDialog extends StatelessWidget {
  final String description;
  final VoidCallback? okClick;

  const WarningDialog({
    super.key,
    required this.description,
    this.okClick,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'GAGAL',
        style: TextStyle(
          color: Colors.red,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(description, textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            okClick?.call();
          },
          child: const Text('OK'),
        ),
      ],
    );
  }
}
```

---

# 7. Halaman UI

## `lib/ui/registrasi_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:tokokita/bloc/registrasi_bloc.dart';
import 'package:tokokita/widget/success_dialog.dart';
import 'package:tokokita/widget/warning_dialog.dart';

class RegistrasiPage extends StatefulWidget {
  const RegistrasiPage({super.key});

  @override
  State<RegistrasiPage> createState() => _RegistrasiPageState();
}

class _RegistrasiPageState extends State<RegistrasiPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiPasswordController = TextEditingController();

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _konfirmasiPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _namaTextField(),
              _emailTextField(),
              _passwordTextField(),
              _passwordKonfirmasiTextField(),
              const SizedBox(height: 20),
              _buttonRegistrasi(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _namaTextField() {
    return TextFormField(
      controller: _namaController,
      decoration: const InputDecoration(labelText: 'Nama'),
      validator: (value) {
        if (value == null || value.trim().length < 3) {
          return 'Nama harus diisi minimal 3 karakter';
        }
        return null;
      },
    );
  }

  Widget _emailTextField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(labelText: 'Email'),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Email harus diisi';
        }
        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
          return 'Email tidak valid';
        }
        return null;
      },
    );
  }

  Widget _passwordTextField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: true,
      decoration: const InputDecoration(labelText: 'Password'),
      validator: (value) {
        if (value == null || value.length < 6) {
          return 'Password harus diisi minimal 6 karakter';
        }
        return null;
      },
    );
  }

  Widget _passwordKonfirmasiTextField() {
    return TextFormField(
      controller: _konfirmasiPasswordController,
      obscureText: true,
      decoration: const InputDecoration(labelText: 'Konfirmasi Password'),
      validator: (value) {
        if (value != _passwordController.text) {
          return 'Konfirmasi Password tidak sama';
        }
        return null;
      },
    );
  }

  Widget _buttonRegistrasi() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submit,
      child: _isLoading
          ? const CircularProgressIndicator()
          : const Text('Registrasi'),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await RegistrasiBloc.registrasi(
        nama: _namaController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => SuccessDialog(
          description: 'Registrasi berhasil, silahkan login',
          okClick: () => Navigator.pop(context),
        ),
      );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => WarningDialog(
          description: 'Registrasi gagal: $e',
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
```

## `lib/ui/login_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:tokokita/bloc/login_bloc.dart';
import 'package:tokokita/helpers/user_info.dart';
import 'package:tokokita/ui/produk_page.dart';
import 'package:tokokita/ui/registrasi_page.dart';
import 'package:tokokita/widget/warning_dialog.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _emailTextField(),
              _passwordTextField(),
              const SizedBox(height: 20),
              _buttonLogin(),
              const SizedBox(height: 24),
              _menuRegistrasi(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emailTextField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(labelText: 'Email'),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Email harus diisi';
        }
        return null;
      },
    );
  }

  Widget _passwordTextField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: true,
      decoration: const InputDecoration(labelText: 'Password'),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Password harus diisi';
        }
        return null;
      },
    );
  }

  Widget _buttonLogin() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submit,
      child: _isLoading
          ? const CircularProgressIndicator()
          : const Text('Login'),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await LoginBloc.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (result.token != null) {
        await UserInfo().setToken(result.token!);
      }
      if (result.userID != null) {
        await UserInfo().setUserID(result.userID!);
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProdukPage()),
      );
    } catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => WarningDialog(
          description: 'Login gagal: $e',
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _menuRegistrasi() {
    return Center(
      child: TextButton(
        child: const Text('Belum punya akun? Registrasi'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RegistrasiPage()),
          );
        },
      ),
    );
  }
}
```

## `lib/ui/produk_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:tokokita/bloc/logout_bloc.dart';
import 'package:tokokita/bloc/produk_bloc.dart';
import 'package:tokokita/model/produk.dart';
import 'package:tokokita/ui/login_page.dart';
import 'package:tokokita/ui/produk_detail.dart';
import 'package:tokokita/ui/produk_form.dart';

class ProdukPage extends StatefulWidget {
  const ProdukPage({super.key});

  @override
  State<ProdukPage> createState() => _ProdukPageState();
}

class _ProdukPageState extends State<ProdukPage> {
  late Future<List<Produk>> _produkFuture;

  @override
  void initState() {
    super.initState();
    _loadProduk();
  }

  void _loadProduk() {
    _produkFuture = ProdukBloc.getProduks();
  }

  Future<void> _refresh() async {
    setState(_loadProduk);
    await _produkFuture;
  }

  Future<void> _openForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProdukForm()),
    );
    if (mounted) setState(_loadProduk);
  }

  Future<void> _logout() async {
    await LogoutBloc.logout();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('List Produk'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _openForm,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(_loadProduk),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Text('Toko Kita', style: TextStyle(fontSize: 22)),
            ),
            ListTile(
              title: const Text('Logout'),
              trailing: const Icon(Icons.logout),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: FutureBuilder<List<Produk>>(
        future: _produkFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Gagal memuat produk:\n${snapshot.error}'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => setState(_loadProduk),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const Center(child: Text('Belum ada data produk'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, index) {
                return ItemProduk(produk: list[index]);
              },
            ),
          );
        },
      ),
    );
  }
}

class ItemProduk extends StatelessWidget {
  final Produk produk;

  const ItemProduk({super.key, required this.produk});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(produk.namaProduk ?? '-'),
        subtitle: Text(
          'Kode: ${produk.kodeProduk ?? '-'}\nHarga: Rp ${produk.hargaProduk ?? 0}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProdukDetail(produk: produk),
            ),
          );
        },
      ),
    );
  }
}
```

## `lib/ui/produk_form.dart`

```dart
import 'package:flutter/material.dart';
import 'package:tokokita/bloc/produk_bloc.dart';
import 'package:tokokita/model/produk.dart';
import 'package:tokokita/widget/success_dialog.dart';
import 'package:tokokita/widget/warning_dialog.dart';

class ProdukForm extends StatefulWidget {
  final Produk? produk;

  const ProdukForm({super.key, this.produk});

  @override
  State<ProdukForm> createState() => _ProdukFormState();
}

class _ProdukFormState extends State<ProdukForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();

  bool get _isUpdate => widget.produk != null;

  @override
  void initState() {
    super.initState();

    if (_isUpdate) {
      _kodeController.text = widget.produk!.kodeProduk ?? '';
      _namaController.text = widget.produk!.namaProduk ?? '';
      _hargaController.text = widget.produk!.hargaProduk?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _hargaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final judul = _isUpdate ? 'UBAH PRODUK' : 'TAMBAH PRODUK';

    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _kodeProdukTextField(),
              _namaProdukTextField(),
              _hargaProdukTextField(),
              const SizedBox(height: 20),
              _buttonSubmit(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kodeProdukTextField() {
    return TextFormField(
      controller: _kodeController,
      decoration: const InputDecoration(labelText: 'Kode Produk'),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Kode Produk harus diisi';
        }
        return null;
      },
    );
  }

  Widget _namaProdukTextField() {
    return TextFormField(
      controller: _namaController,
      decoration: const InputDecoration(labelText: 'Nama Produk'),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Nama Produk harus diisi';
        }
        return null;
      },
    );
  }

  Widget _hargaProdukTextField() {
    return TextFormField(
      controller: _hargaController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Harga'),
      validator: (value) {
        if (value == null || int.tryParse(value) == null) {
          return 'Harga harus berupa angka';
        }
        if (int.parse(value) <= 0) {
          return 'Harga harus lebih dari 0';
        }
        return null;
      },
    );
  }

  Widget _buttonSubmit() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submit,
      child: _isLoading
          ? const CircularProgressIndicator()
          : Text(_isUpdate ? 'UBAH' : 'SIMPAN'),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final produk = Produk(
      id: widget.produk?.id,
      kodeProduk: _kodeController.text.trim(),
      namaProduk: _namaController.text.trim(),
      hargaProduk: int.parse(_hargaController.text),
    );

    try {
      final success = _isUpdate
          ? await ProdukBloc.updateProduk(produk: produk)
          : await ProdukBloc.addProduk(produk: produk);

      if (!success) {
        throw Exception('Server tidak mengonfirmasi penyimpanan data');
      }

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => SuccessDialog(
          description: _isUpdate
              ? 'Data produk berhasil diubah'
              : 'Data produk berhasil disimpan',
        ),
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => WarningDialog(
          description: 'Gagal menyimpan produk: $e',
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
```

## `lib/ui/produk_detail.dart`

```dart
import 'package:flutter/material.dart';
import 'package:tokokita/bloc/produk_bloc.dart';
import 'package:tokokita/model/produk.dart';
import 'package:tokokita/ui/produk_form.dart';
import 'package:tokokita/widget/success_dialog.dart';
import 'package:tokokita/widget/warning_dialog.dart';

class ProdukDetail extends StatefulWidget {
  final Produk produk;

  const ProdukDetail({super.key, required this.produk});

  @override
  State<ProdukDetail> createState() => _ProdukDetailState();
}

class _ProdukDetailState extends State<ProdukDetail> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final produk = widget.produk;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Produk')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Kode : ${produk.kodeProduk ?? '-'}',
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                'Nama : ${produk.namaProduk ?? '-'}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                'Harga : Rp ${produk.hargaProduk ?? 0}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 24),
              _tombolHapusEdit(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tombolHapusEdit() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProdukForm(produk: widget.produk),
              ),
            );
            if (mounted) Navigator.pop(context, true);
          },
          child: const Text('EDIT'),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: _isDeleting ? null : confirmHapus,
          child: _isDeleting
              ? const CircularProgressIndicator()
              : const Text('DELETE'),
        ),
      ],
    );
  }

  Future<void> confirmHapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: const Text('Yakin ingin menghapus data ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true || widget.produk.id == null) return;

    setState(() => _isDeleting = true);

    try {
      final success = await ProdukBloc.deleteProduk(id: widget.produk.id!);
      if (!success) throw Exception('Server tidak mengonfirmasi penghapusan');

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => const SuccessDialog(
          description: 'Data produk berhasil dihapus',
        ),
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => WarningDialog(
          description: 'Gagal menghapus produk: $e',
        ),
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }
}
```

---

# 8. `lib/main.dart`

Memeriksa token saat aplikasi dibuka. Jika token tersedia, buka halaman produk; jika tidak, buka halaman login.

```dart
import 'package:flutter/material.dart';
import 'package:tokokita/helpers/user_info.dart';
import 'package:tokokita/ui/login_page.dart';
import 'package:tokokita/ui/produk_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget? _page;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final token = await UserInfo().getToken();

    if (!mounted) return;

    setState(() {
      _page = token != null && token.isNotEmpty
          ? const ProdukPage()
          : const LoginPage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toko Kita',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: _page ??
          const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
    );
  }
}
```

---

# 9. Menjalankan dan memeriksa aplikasi

Jalankan perintah berikut dari folder proyek `tokokita`:

```bash
flutter pub get
flutter analyze
flutter run
```

Pastikan server CodeIgniter 4 sudah berjalan pada port `8081`.

## Urutan pengujian aplikasi

1. Jalankan aplikasi. Karena belum ada token tersimpan, halaman Login tampil.
2. Tekan menu Registrasi.
3. Isi nama, email, password, dan konfirmasi password. Coba registrasi.
4. Kembali ke Login dan login menggunakan akun yang telah dibuat.
5. Setelah login berhasil, halaman List Produk tampil dan mengambil data dari `GET /produk`.
6. Tekan tombol tambah (+), isi kode produk, nama produk, dan harga, lalu simpan. Periksa request `POST /produk`.
7. Pilih salah satu produk untuk membuka Detail Produk.
8. Tekan EDIT, ubah data, lalu simpan. Periksa request `PUT /produk/{id}`.
9. Buka detail produk lagi, tekan DELETE, lalu konfirmasi. Periksa request `DELETE /produk/{id}`.
10. Buka menu drawer dan tekan Logout. Token lokal dihapus dan aplikasi kembali ke Login.

## 10. Catatan penyesuaian terhadap modul dan backend proyek

Ada beberapa penyesuaian teknis yang diperlukan agar kode modul cocok dengan backend yang sudah dibuat:

- Modul 5 mencontohkan `baseUrl` lama `http://10.0.2.2/toko-api/public`. Proyek ini menggunakan server `localhost:8081`, sehingga alamat emulator disesuaikan menjadi `http://10.0.2.2:8081`.
- Modul 5 mencontohkan update dengan `POST /produk/{id}/update`. Backend proyek ini menggunakan `PUT /produk/{id}`, sehingga kode menggunakan method PUT dan URL tersebut.
- Modul 5 mencontohkan body form sebagai data form biasa. Helper di dokumen ini menggunakan JSON (`Content-Type: application/json`). Jika backend menerima form-urlencoded saja, ubah helper `post` dan `put` menjadi mengirim `body: data` dan hilangkan header JSON.
- Kode modul untuk tombol konfirmasi hapus pada detail produk mengarahkan ke form produk. Itu tidak menjalankan penghapusan. Di sini tombol Ya memanggil `ProdukBloc.deleteProduk()` sehingga benar-benar menjalankan DELETE.
- Model Login mengikuti struktur response modul: `data.token` dan `data.user.id/email`. Pastikan response login backend memiliki struktur tersebut.
- Helper mengirim Bearer Token hanya jika token tersedia. Jika backend tidak memakai autentikasi untuk endpoint produk, request tetap dikirim tanpa token saat token belum tersedia. Jika backend mewajibkan token, pastikan token login benar-benar dikembalikan dan disimpan.
- Kode mengasumsikan response daftar produk memiliki bentuk `{ "data": [ ... ] }` dan response operasi memiliki field `status` bernilai boolean. Jika bentuk response aktual berbeda, sesuaikan parsing di `ProdukBloc` berdasarkan JSON yang terlihat di Postman.

## 11. Checklist file

- [ ] `lib/model/login.dart`
- [ ] `lib/model/registrasi.dart`
- [ ] `lib/model/produk.dart`
- [ ] `lib/helpers/user_info.dart`
- [ ] `lib/helpers/api_exception.dart`
- [ ] `lib/helpers/api_url.dart`
- [ ] `lib/helpers/api.dart`
- [ ] `lib/bloc/registrasi_bloc.dart`
- [ ] `lib/bloc/login_bloc.dart`
- [ ] `lib/bloc/logout_bloc.dart`
- [ ] `lib/bloc/produk_bloc.dart`
- [ ] `lib/widget/success_dialog.dart`
- [ ] `lib/widget/warning_dialog.dart`
- [ ] `lib/ui/registrasi_page.dart`
- [ ] `lib/ui/login_page.dart`
- [ ] `lib/ui/produk_page.dart`
- [ ] `lib/ui/produk_form.dart`
- [ ] `lib/ui/produk_detail.dart`
- [ ] `lib/main.dart`
