import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:sa3dny/core/constants/app_routes.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/features/auth/data/datasource/auth_remote_datasource.dart';
import 'package:sa3dny/features/auth/login/presentation/views/widgets/dont_have_an_account_widget.dart';
import 'package:sa3dny/features/auth/login/presentation/views/widgets/forgot_password_view.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_button.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_logo_widget.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_text_field.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'package:sa3dny/core/utils/app_validators.dart';
import 'package:sa3dny/core/widgets/language_switcher_widget.dart';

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
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade800,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
      final model = await AuthRemoteDatasource().login(
        email:    email!.trim(),
        password: password!,
      );

      await TokenStorage.saveUserData(
        token:  model.token,
        role:   model.role,
        name:   model.name,
        email:  model.email,
        userId: model.id,
      );

      if (!mounted) return;

      // ✅ توجيه حسب الـ role
      switch (model.role) {
        case 'Provider':
          Navigator.pushReplacementNamed(context, AppRoutes.providerHome);
          break;
        case 'Admin':
          // لو عندك admin view هتضيفه هنا
          Navigator.pushReplacementNamed(context, AppRoutes.home);
          break;
        case 'Customer':
        default:
          Navigator.pushReplacementNamed(context, AppRoutes.home);
          break;
      }
    } on DioException catch (e) {
      if (mounted) {
        String errorMsg = e.response?.data?['message'] ??
            S.of(context).invalidCredentialsError;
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
                  onPressed: () =>
                      setState(() => isObscure = !isObscure),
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
                          builder: (_) => const ForgotPasswordView()),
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
              const SizedBox(height: 20),

              const DontHaveAnAccountWidget(),
              const SizedBox(height: 16),

              Row(
                children: [
                  const Expanded(child: Divider(color: Color(0xFFE8ECF4))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'OR',
                      style: TextStyle(
                          color: Colors.grey.shade400, fontSize: 12),
                    ),
                  ),
                  const Expanded(child: Divider(color: Color(0xFFE8ECF4))),
                ],
              ),
              const SizedBox(height: 16),

              // ── Become Provider Button ─────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                      context, AppRoutes.registerProvider),
                  icon: const Icon(
                    Icons.handyman_outlined,
                    color: Color(0xFF007052),
                  ),
                  label: Text(
                    S.of(context).becomeProvider,
                    style: const TextStyle(
                      color: Color(0xFF007052),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                        color: Color(0xFF007052), width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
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