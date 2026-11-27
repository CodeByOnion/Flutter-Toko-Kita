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
