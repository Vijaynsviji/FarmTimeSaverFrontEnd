


  bool isValidEmail(String email) {
    final emailRegex = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$");
    return emailRegex.hasMatch(email);
  }

  bool isValidPassword(String password) {
    return password.length >= 6; // Minimum 6 characters for example
  }

  bool isValidName(String name) {
    final nameRegex = RegExp(r"^[A-Za-z\s]+$");  // Only letters and spaces allowed
    return nameRegex.hasMatch(name);
  }

  bool isValidPhoneNumber(String phoneNumber) {
    // Regular expression to match a valid phone number
    final RegExp regex = RegExp(r'^\d{10}$'); // Matches exactly 10 digits
    return regex.hasMatch(phoneNumber);
  }



