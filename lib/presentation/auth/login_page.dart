import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zoom_cashier/controller/auth_controller.dart';
import 'package:zoom_cashier/presentation/components/custom_button.dart';
import 'package:zoom_cashier/presentation/components/custom_snackbar.dart';
import 'package:zoom_cashier/presentation/components/custom_textfield.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();
  final RxBool _obsecurePassword = true.obs;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      AppSnackbar.error('Username atau password tidak boleh kosong', title: 'Login Gagal');
      return;
    }

    await _authController.login(username, password);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 600;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              width: isWideScreen ? 400 : double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: isWideScreen ? 40 : 24,
                vertical: 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Icon(
                    Icons.lock,
                    size: isWideScreen ? 100 : 80,
                    color: Colors.blueAccent,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'SPORT & ENTERTAINMENT',
                    style: GoogleFonts.poppins(
                      fontSize: isWideScreen ? 24 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Username Field
                  CustomTextField(
                    textColor: Colors.white,
                    labelText: 'Username',
                    obscureText: false,
                    keyboardType: TextInputType.text,
                    controller: _usernameController,
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () => CustomTextField(
                      textColor: Colors.white,
                      labelText: 'Password',
                      obscureText: _obsecurePassword.value,
                      keyboardType: TextInputType.visiblePassword,
                      controller: _passwordController,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obsecurePassword.value == true
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          _obsecurePassword.value = !_obsecurePassword.value;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Tombol Login
                  CustomButton(
                    labelText: 'Login',
                    onPressed: _handleLogin,
                    textColor: Colors.white,
                    isLoading: false,
                    animationDuration: Duration(milliseconds: 300),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    buttonType: ButtonType.filled,
                    backgroundColor: Colors.blue.shade900,
                    width: MediaQuery.of(context).size.width * 0.4 - 80,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
