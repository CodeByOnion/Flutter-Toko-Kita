class ApiUrl {
  // Menggunakan localhost:8082 dengan `adb reverse tcp:8082 tcp:8082` untuk HP fisik.
  static const String baseUrl = 'http://localhost:8082';

  static const String registrasi = '$baseUrl/registrasi';
  static const String login = '$baseUrl/login';
  static const String listProduk = '$baseUrl/produk';
  static const String createProduk = '$baseUrl/produk';

  static String showProduk(int id) => '$baseUrl/produk/$id';

  static String updateProduk(int id) => '$baseUrl/produk/$id';

  static String deleteProduk(int id) => '$baseUrl/produk/$id';
}
