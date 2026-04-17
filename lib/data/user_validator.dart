class Validator {
  static String? validateUsername(String username) {
    if (username.isEmpty) return 'Username cannot be empty';
    if (RegExp(r'\d').hasMatch(username)) return 'Username cannot contain numbers';
    return null;
  }

  static String? validateEmail(String email) {
    if (email.isEmpty) return 'Email cannot be empty';
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) return 'Enter a valid email';
    return null;
  }

  static String? validatePassword(String password) {
    if (password.isEmpty) return 'Password cannot be empty';
    if (password.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? validateConfirmPassword(String password, String confirmPassword) {
    if (password != confirmPassword) return 'Passwords do not match';
    return null;
  }
}
