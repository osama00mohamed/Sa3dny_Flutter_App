import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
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

              /// 🔹 Forgot Password Link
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
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    formKey.currentState!.save();

                    debugPrint("Login success: $email");

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const HomeView()),
                    );
                  }
                },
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
