import 'package:flutter/material.dart';
import 'package:sa3dny/core/utils/app_validators.dart';
import 'package:sa3dny/core/widgets/custom_back_button.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_button.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_text_field.dart';
import 'package:sa3dny/features/auth/presentation/views/verify/password_changed_view.dart';
import 'package:sa3dny/generated/l10n.dart';

class CreateNewPasswordView extends StatefulWidget {
  const CreateNewPasswordView({super.key});

  @override
  State<CreateNewPasswordView> createState() => _CreateNewPasswordViewState();
}

class _CreateNewPasswordViewState extends State<CreateNewPasswordView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String? password;
  bool isObscure = true;
  bool isConfirmObscure = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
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
                const SizedBox(height: 30),
                Text(
                  S.of(context).createNewPassword,
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  S.of(context).createNewPasswordDescription,
                  style: const TextStyle(
                      fontSize: 14, color: Colors.grey, height: 1.5),
                ),
                const SizedBox(height: 32),
                CustomTextField(
                  hintText: S.of(context).newPassword,
                  obscureText: isObscure,
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => isObscure = !isObscure),
                    icon: Icon(isObscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                  ),
                  validator: (v) => AppValidators.validatePassword(
                      v, S.of(context).thisIsRequired),
                  onChanged: (v) => password = v,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  hintText: S.of(context).confirmPassword,
                  obscureText: isConfirmObscure,
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => isConfirmObscure = !isConfirmObscure),
                    icon: Icon(isConfirmObscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty)
                      return S.of(context).thisIsRequired;
                    if (v != password) return S.of(context).passwordNotMatch;
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: S.of(context).resetPassword,
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const PasswordChangedView()),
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
