class AppValidator {
  AppValidator._();

  static String? validateNotEmpty(String? value,
      [String fieldName = 'Ce champ']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    final valid =
        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim());
    return valid ? null : 'Email invalide';
  }

  static String? validateNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Valeur requise';
    if (double.tryParse(value) == null) return 'Valeur numérique invalide';
    return null;
  }

  static String? validatePositiveNumber(String? value) {
    final err = validateNumber(value);
    if (err != null) return err;
    if (double.parse(value!) <= 0) return 'La valeur doit être positive';
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.trim().length < 6) {
      return 'Minimum 6 caractères';
    }
    return null;
  }
}
