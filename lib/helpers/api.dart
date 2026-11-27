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
