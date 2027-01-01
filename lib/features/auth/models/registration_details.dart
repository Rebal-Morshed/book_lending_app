class RegistrationDetails {
  const RegistrationDetails({
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.password,
    required this.passwordConfirmation,
    this.email,
  });

  final String firstName;
  final String lastName;
  final String phone;
  final String password;
  final String passwordConfirmation;
  final String? email;
}
