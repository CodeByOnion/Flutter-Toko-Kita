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
