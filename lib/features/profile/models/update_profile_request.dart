class UpdateProfileRequest {
  const UpdateProfileRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phone;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'f_name': firstName,
        'l_name': lastName,
        'email': email,
        'phone': phone,
      };
}
