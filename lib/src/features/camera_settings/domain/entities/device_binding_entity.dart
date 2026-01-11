class DeviceBindingEntity {
  final String did;
  final String sn;
  final String alias;
  final String dtype;
  final String username;
  final String password;

  DeviceBindingEntity({
    required this.did,
    required this.sn,
    required this.alias,
    required this.dtype,
    required this.username,
    required this.password,
  });
}

class BindResult {
  final String? encrypt;
  final String? sCode;
  final int? id;

  BindResult({this.encrypt, this.sCode, this.id});
}

class SCodeResult {
  final bool isValid;
  final String? sCode;

  SCodeResult({required this.isValid, this.sCode});
}

class AuthResult {
  final String result;
  final String? did;
  final String? scodeFailed;

  AuthResult({required this.result, this.did, this.scodeFailed});
}
