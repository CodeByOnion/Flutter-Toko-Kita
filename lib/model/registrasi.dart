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
