import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ضروري لاستخدام Formatters
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_button.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_logo_widget.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_text_field.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'package:sa3dny/core/utils/app_validators.dart';
import 'package:sa3dny/core/widgets/language_switcher_widget.dart';

class RegisterViewBody extends StatefulWidget {
  const RegisterViewBody({super.key});

  @override
  State<RegisterViewBody> createState() => _RegisterViewBodyState();
}

class _RegisterViewBodyState extends State<RegisterViewBody> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String? name, phone, email, password;
  String? selectedArea;
  bool isObscure = true;
  bool isConfirmObscure = true;

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> areas = [
      {'id': 'ferial', 'name': S.of(context).ferial},
      {'id': 'masnaa', 'name': S.of(context).mousna3Sayed},
      {'id': 'gov_street', 'name': S.of(context).governorateStreet},
      {'id': 'libraries', 'name': S.of(context).libraries},
      {'id': 'asmaa_square', 'name': S.of(context).asmaaAllahSquare},
      {'id': 'station', 'name': S.of(context).station},
      {'id': 'fateh', 'name': S.of(context).fateh},
      {'id': 'hamraa', 'name': S.of(context).hamraa},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const SizedBox(height: 10),
              const LanguageSwitcherWidget(),
              const SizedBox(height: 10),
              const CustomLogoWidget(height: 120),
              const SizedBox(height: 20),

              /// Full Name: يمنع الأرقام ويحدد 50 حرف كحد أقصى
              CustomTextField(
                hintText: S.of(context).fullName,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'[0-9]')),
                  LengthLimitingTextInputFormatter(50),
                ],
                validator: (value) => AppValidators.validateFullName(
                    value, S.of(context).thisIsRequired),
                onSaved: (value) => name = value,
              ),
              const SizedBox(height: 16),

              /// Phone: يقبل أرقام فقط ويحدد 11 رقم بالضبط
              CustomTextField(
                hintText: S.of(context).phone,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                validator: (value) => AppValidators.validatePhone(
                    value, S.of(context).thisIsRequired),
                onSaved: (value) => phone = value,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                decoration: _buildDropdownDecoration(
                    S.of(context).yourLocationInAssuit),
                items: areas.map((area) {
                  return DropdownMenuItem<String>(
                    value: area['id'],
                    child: Text(area['name']!),
                  );
                }).toList(),
                onChanged: (value) => setState(() => selectedArea = value),
                onSaved: (value) => selectedArea = value,
                validator: (value) =>
                    value == null ? S.of(context).thisIsRequired : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                hintText: S.of(context).email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) => AppValidators.validateEmail(
                    value, S.of(context).thisIsRequired),
                onSaved: (value) => email = value,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                hintText: S.of(context).password,
                obscureText: isObscure,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => isObscure = !isObscure),
                  icon: Icon(isObscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
                ),
                validator: (value) => AppValidators.validatePassword(
                    value, S.of(context).thisIsRequired),
                onChanged: (value) => password = value,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                hintText: S.of(context).passwordConfirmation,
                obscureText: isConfirmObscure,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => isConfirmObscure = !isConfirmObscure),
                  icon: Icon(isConfirmObscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return S.of(context).thisIsRequired;
                  }
                  if (value != password) {
                    return S.of(context).passwordNotMatch;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              CustomButton(
                text: S.of(context).register,
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    formKey.currentState!.save();
                    debugPrint("Registered: $name - $email - $selectedArea");
                  }
                },
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(S.of(context).alreadyHaveAccount),
                  TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                    child: Text(
                      S.of(context).login,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF007052),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _buildDropdownDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      fillColor: const Color(0xFFF7F8F9),
      filled: true,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE8ECF4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF007052), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}