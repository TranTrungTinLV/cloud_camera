class ChangePasswordEntity {
  final String did;
  final String oldPassword;
  final String newPassword;

  ChangePasswordEntity({required this.did, required this.oldPassword, required this.newPassword});
}
