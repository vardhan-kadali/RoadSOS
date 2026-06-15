import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glowing_button.dart';
import '../../core/utils/helpers.dart';

import '../dashboard/home_dashboard.dart';
import 'signup_screen.dart';
import 'auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final AuthService authService =
      AuthService();

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                const SizedBox(height: 60),

                const Text(
                  "Welcome Back!",
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  "Login to continue",
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 40),

                _buildTextField(
                  controller: emailController,
                  hint: "Email or Phone",
                  icon: Icons.email,
                ),

                const SizedBox(height: 20),

                _buildTextField(
                  controller: passwordController,
                  hint: "Password",
                  icon: Icons.lock,
                  isPassword: true,
                ),

                const SizedBox(height: 14),

                Align(
                  alignment: Alignment.centerRight,

                  child: TextButton(
                    onPressed: () {},

                    child: const Text(
                      "Forgot Password?",
                      style: TextStyle(
                        color: AppColors.red,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                isLoading
                    ? const Center(
                        child:
                            CircularProgressIndicator(
                          color: AppColors.red,
                        ),
                      )

                    : GlowingButton(
                        text: "Login",

                        onTap: () async {

                          if (emailController
                                  .text.isEmpty ||
                              passwordController
                                  .text.isEmpty) {

                            Helpers.showSnackBar(
                              context,
                              "Please fill all fields",
                            );

                            return;
                          }

                          setState(() {
                            isLoading = true;
                          });

                          bool success =
                              await authService.login(
                            email:
                                emailController.text,
                            password:
                                passwordController.text,
                          );

                          if (!mounted) return;

                          setState(() {
                            isLoading = false;
                          });

                          if (success) {
                            if (!context.mounted) return;
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const HomeDashboard(),
                              ),
                            );
                          } else {
                            if (!context.mounted) return;
                            Helpers.showSnackBar(
                              context,
                              "Login Failed",
                            );
                          }
                        },
                      ),

                const SizedBox(height: 40),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [

                    const Text(
                      "Don't have an account?",
                      style: TextStyle(
                        color: Colors.white60,
                      ),
                    ),

                    TextButton(
                      onPressed: () {

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const SignupScreen(),
                          ),
                        );
                      },

                      child: const Text(
                        "Sign Up",
                        style: TextStyle(
                          color: AppColors.red,
                        ),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {

    return TextField(
      controller: controller,
      obscureText: isPassword,

      style: const TextStyle(
        color: Colors.white,
      ),

      decoration: InputDecoration(

        hintText: hint,

        hintStyle: const TextStyle(
          color: Colors.white38,
        ),

        prefixIcon: Icon(
          icon,
          color: AppColors.red,
        ),

        filled: true,

        fillColor: AppColors.card,

        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
