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
