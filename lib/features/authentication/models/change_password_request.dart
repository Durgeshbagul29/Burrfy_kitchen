class ChangePasswordRequest {
  const ChangePasswordRequest({
    required this.currentPassword,
    required this.password,
    required this.confirmPassword,
  });

  final String currentPassword;
  final String password;
  final String confirmPassword;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'current_password': currentPassword,
        'password': password,
        'confirm_password': confirmPassword,
      };
}
