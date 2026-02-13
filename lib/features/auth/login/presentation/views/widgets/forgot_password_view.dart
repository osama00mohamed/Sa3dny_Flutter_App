import 'package:flutter/material.dart';
// استيراد الملف الجديد
import 'package:sa3dny/core/widgets/custom_back_button.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_button.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_text_field.dart';
import 'package:sa3dny/features/auth/verify/presentation/views/otp_view.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'package:sa3dny/core/widgets/language_switcher_widget.dart';
import 'package:sa3dny/core/utils/app_validators.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String? email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        // استخدام الزر الجديد هنا
        leading: const Padding(
          padding: EdgeInsets.only(left: 12.0, top: 8.0, bottom: 8.0),
          child: CustomBackButton(),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: LanguageSwitcherWidget(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),
                Text(
                  S.of(context).forgotPassword,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF007052),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  S.of(context).forgotPasswordDescription,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 32),
                CustomTextField(
                  hintText: S.of(context).enterYourEmail,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => AppValidators.validateEmail(
                    value,
                    S.of(context).thisIsRequired,
                  ),
                  onSaved: (value) => email = value,
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: S.of(context).sendCode,
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                      debugPrint("Send reset code to: $email");
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const OtpView(),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
