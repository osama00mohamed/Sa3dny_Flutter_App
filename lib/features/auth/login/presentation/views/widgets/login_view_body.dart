import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/features/auth/data/auth_service.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_button.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_logo_widget.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_text_field.dart';
import 'package:sa3dny/features/home/presentation/views/home_view.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'package:sa3dny/core/utils/app_validators.dart';
import 'package:sa3dny/core/widgets/language_switcher_widget.dart';
import 'dont_have_an_account_widget.dart';
import 'forgot_password_view.dart';

class LoginViewBody extends StatefulWidget {
  const LoginViewBody({super.key});

  @override
  State<LoginViewBody> createState() => _LoginViewBodyState();
}

class _LoginViewBodyState extends State<LoginViewBody> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String? email, password;
  bool isObscure = true;
  bool _isLoading = false;

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();

    setState(() => _isLoading = true);

    try {
      final data = await AuthService().login(
        email: email!.trim(),
        password: password!,
      );

      // ✅ طباعة الداتا كاملة للتأكد من المسميات
      debugPrint("🔍 Full Server Response: $data");

      // ✅ التقاط الـ Identity ID (UserId) لضمان عدم حدوث 404 في الـ GET
      final String capturedUserId = (data["userId"] ?? 
                                     data["id"] ?? 
                                     data["uId"] ?? 
                                     data["uid"])?.toString() ?? "";

      debugPrint("🆔 Saved User ID: $capturedUserId");

      await TokenStorage.saveUserData(
        token: data["token"]?.toString() ?? "",
        role: data["role"]?.toString() ?? "",
        name: data["name"]?.toString() ?? "",
        email: data["email"]?.toString() ?? "",
        userId: capturedUserId, 
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeView()),
      );

    } on DioException catch (e) {
      if (mounted) {
        String errorMsg = e.response?.data?['message'] ?? S.of(context).invalidCredentialsError;
        _showErrorSnackBar(errorMsg);
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar(S.of(context).invalidCredentialsError);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const LanguageSwitcherWidget(),
              const SizedBox(height: 10),
              const CustomLogoWidget(),
              const SizedBox(height: 10),
              _buildAnimatedWelcome(context),
              const SizedBox(height: 32),

              CustomTextField(
                hintText: S.of(context).email,
                validator: (value) => AppValidators.validateEmail(
                  value,
                  S.of(context).thisIsRequired,
                ),
                onSaved: (value) => email = value,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                hintText: S.of(context).password,
                obscureText: isObscure,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => isObscure = !isObscure),
                  icon: Icon(
                    isObscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: Colors.grey,
                  ),
                ),
                validator: (value) => AppValidators.validatePassword(
                  value,
                  S.of(context).thisIsRequired,
                ),
                onSaved: (value) => password = value,
              ),

              const SizedBox(height: 12),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ForgotPasswordView(),
                      ),
                    );
                  },
                  child: Text(
                    S.of(context).forgotPassword,
                    style: const TextStyle(
                      color: Color(0xFF007052),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              CustomButton(
                text: S.of(context).login,
                isLoading: _isLoading,
                onPressed: _handleLogin,
              ),

              const SizedBox(height: 40),
              const DontHaveAnAccountWidget(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedWelcome(BuildContext context) {
    return SizedBox(
      height: 80,
      child: AnimatedTextKit(
        key: ValueKey(Localizations.localeOf(context).languageCode),
        totalRepeatCount: 1,
        repeatForever: false,
        animatedTexts: [
          TypewriterAnimatedText(
            S.of(context).welcome,
            textStyle: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF007052),
            ),
            speed: const Duration(milliseconds: 80),
          ),
        ],
      ),
    );
  }
}