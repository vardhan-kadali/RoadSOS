class AuthService {

  // LOGIN
  Future<bool> login({
    required String email,
    required String password,
  }) async {

    await Future.delayed(
      const Duration(seconds: 2),
    );

    // Add Firebase login logic here

    return true;
  }

  // SIGNUP
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {

    await Future.delayed(
      const Duration(seconds: 2),
    );

    // Add Firebase signup logic here

    return true;
  }

  // LOGOUT
  Future<void> logout() async {

    // Firebase logout logic

  }

  // RESET PASSWORD
  Future<void> resetPassword(
    String email,
  ) async {

    // Firebase reset password logic

  }
}