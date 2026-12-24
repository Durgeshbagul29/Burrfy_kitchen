class VerifyResetTokenRequest {
  const VerifyResetTokenRequest({
    required this.email,
    required this.resetToken,
  });

  final String email;
  final String resetToken;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'email': email,
        'reset_token': resetToken,
      };
}
