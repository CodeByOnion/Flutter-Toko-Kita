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
