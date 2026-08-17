class Validators {
  Validators._();

  static String? requiredField(
    String? value, {
    String fieldName = 'Field',
  }) {
    if (value == null ||
        value.trim().isEmpty) {
      return '$fieldName is required.';
    }

    return null;
  }

  static String? name(
    String? value,
  ) {
    if (value == null ||
        value.trim().isEmpty) {
      return 'Name is required.';
    }

    if (value.trim().length < 2) {
      return 'Enter a valid name.';
    }

    return null;
  }

  static String? username(
    String? value,
  ) {
    if (value == null ||
        value.trim().isEmpty) {
      return 'Username is required.';
    }

    if (value.trim().length < 3) {
      return 'Username must be at least 3 characters.';
    }

    return null;
  }

  static String? email(
    String? value,
  ) {
    final email =
        value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Email is required.';
    }

    final pattern = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if (!pattern.hasMatch(email)) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  static String? password(
    String? value,
  ) {
    if (value == null ||
        value.isEmpty) {
      return 'Password is required.';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    return null;
  }

  static String? confirmPassword(
    String? value,
    String password,
  ) {
    if (value == null ||
        value.isEmpty) {
      return 'Confirm your password.';
    }

    if (value != password) {
      return 'Passwords do not match.';
    }

    return null;
  }

  static String? phone(
    String? value, {
    bool required = false,
  }) {
    final phone =
        value?.trim() ?? '';

    if (phone.isEmpty) {
      return required
          ? 'Phone number is required.'
          : null;
    }

    final cleaned = phone.replaceAll(
      RegExp(r'[\s\-\(\)]'),
      '',
    );

    if (!RegExp(
      r'^\+?[0-9]{7,15}$',
    ).hasMatch(cleaned)) {
      return 'Enter a valid phone number.';
    }

    return null;
  }

  static String? postalCode(
    String? value,
  ) {
    final postal =
        value?.trim() ?? '';

    if (postal.isEmpty) {
      return null;
    }

    if (postal.length < 3) {
      return 'Enter a valid postal code.';
    }

    return null;
  }
}