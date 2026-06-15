import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glowing_button.dart';
import '../../core/utils/helpers.dart';
import '../dashboard/home_dashboard.dart';
import 'auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() =>
      _SignupScreenState();
}

class _SignupScreenState
    extends State<SignupScreen> {

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final AuthService authService = AuthService();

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

                const SizedBox(height: 40),

                const Text(
                  "Create Account",
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  "Join RoadSoS AI for smarter safety",
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 40),

                _buildTextField(
                  controller: nameController,
                  hint: "Full Name",
                  icon: Icons.person,
                ),

                const SizedBox(height: 20),

                _buildTextField(
                  controller: emailController,
                  hint: "Email Address",
                  icon: Icons.email,
                ),

                const SizedBox(height: 20),

                _buildTextField(
                  controller: passwordController,
                  hint: "Password",
                  icon: Icons.lock,
                  isPassword: true,
                ),

                const SizedBox(height: 40),

                isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : GlowingButton(
                        text: "Sign Up",

                        onTap: () async {
                          if (nameController.text.isEmpty ||
                              emailController.text.isEmpty ||
                              passwordController.text.isEmpty) {

                            Helpers.showSnackBar(
                              context,
                              "Please fill all fields",
                            );

                            return;
                          }

                          setState(() {
                            isLoading = true;
                          });

                          final success = await authService.signup(
                            name: nameController.text,
                            email: emailController.text,
                            password: passwordController.text,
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
                                builder: (_) => const HomeDashboard(),
                              ),
                            );
                          } else {
                            if (!context.mounted) return;
                            Helpers.showSnackBar(
                              context,
                              "Signup failed",
                            );
                          }
                        },
                      ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [

                    const Text(
                      "Already have an account?",
                      style: TextStyle(
                        color: Colors.white60,
                      ),
                    ),

                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },

                      child: const Text(
                        "Login",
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
