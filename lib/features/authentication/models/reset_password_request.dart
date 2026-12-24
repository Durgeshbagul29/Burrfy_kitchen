class ResetPasswordRequest {
  const ResetPasswordRequest({
    required this.email,
    required this.resetToken,
    required this.password,
    required this.confirmPassword,
  });

  final String email;
  final String resetToken;
  final String password;
  final String confirmPassword;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'email': email,
        'reset_token': resetToken,
        'password': password,
        'confirm_password': confirmPassword,
      };
}
