class AppValidators {
  static String? validateEmail(String? value, String requiredMsg) {
    if (value == null || value.isEmpty) return requiredMsg;
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return "Please enter a valid email";
    }
    return null;
  }

  static String? validatePassword(String? value, String requiredMsg) {
    if (value == null || value.isEmpty) return requiredMsg;
    if (value.length < 8) return "Password must be at least 8 characters";
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return "Password must contain at least one uppercase letter";
    }
    return null;
  }

  static String? validateFullName(String? value, String requiredMsg) {
    if (value == null || value.isEmpty) return requiredMsg;
    if (value.length > 50) return "Name must not exceed 50 characters";
    return null;
  }

  static String? validatePhone(String? value, String requiredMsg) {
    if (value == null || value.isEmpty) return requiredMsg;
    if (value.length != 11) return "Phone number must be exactly 11 digits";
    return null;
  }
}