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
