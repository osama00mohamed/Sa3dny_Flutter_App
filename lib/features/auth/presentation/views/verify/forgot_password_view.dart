import 'package:flutter/material.dart';
import 'package:sa3dny/core/utils/app_validators.dart';
import 'package:sa3dny/core/widgets/custom_back_button.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_button.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_text_field.dart';
import 'package:sa3dny/features/auth/presentation/views/verify/otp_view.dart';
import 'package:sa3dny/generated/l10n.dart';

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
        leading: const Padding(
          padding: EdgeInsets.only(left: 12.0, top: 8.0, bottom: 8.0),
          child: CustomBackButton(),
        ),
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
                  style:
                      const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 32),
                CustomTextField(
                  hintText: S.of(context).enterYourEmail,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => AppValidators.validateEmail(
                      v, S.of(context).thisIsRequired),
                  onSaved: (v) => email = v,
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: S.of(context).sendCode,
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const OtpView()),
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
