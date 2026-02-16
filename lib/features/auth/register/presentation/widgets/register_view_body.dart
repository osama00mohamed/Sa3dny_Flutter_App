import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sa3dny/features/auth/data/auth_service.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_button.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_logo_widget.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_text_field.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'package:sa3dny/core/utils/app_validators.dart';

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
  bool _isLoading = false;
  String role = "User";

  void _showCustomSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade800 : const Color(0xFF007052),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _handleRegister() async {
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();

    setState(() => _isLoading = true);

    try {
      await AuthService().register(
        fullName: name!.trim(),
        phone: phone!.trim(),
        location: selectedArea!,
        email: email!.trim(),
        password: password!,
        confirmPassword: password!,
        role: role,
      );

      if (!mounted) return;

      // رسالة النجاح مترجمة بناءً على اختيارك
      _showCustomSnackBar(S.of(context).successLoginNow, isError: false);

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) Navigator.pushReplacementNamed(context, '/login');
      });

    } on DioException catch (e) {
      String errorMessage;
      if (e.type == DioExceptionType.connectionError || e.type == DioExceptionType.connectionTimeout) {
        errorMessage = S.of(context).noInternetError;
      } else if (e.response?.statusCode == 409) {
        errorMessage = S.of(context).accountAlreadyExists;
      } else {
        errorMessage = S.of(context).invalidCredentialsError;
      }
      
      if (!mounted) return;
      _showErrorSnackBar(errorMessage);
    } catch (e) {
      if (!mounted) return;
      _showCustomSnackBar(S.of(context).generalError);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // دالة مساعدة لعرض أخطاء SnackBar
  void _showErrorSnackBar(String message) {
    _showCustomSnackBar(message, isError: true);
  }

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
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              const CustomLogoWidget(height: 120),
              const SizedBox(height: 20),

              CustomTextField(
                hintText: S.of(context).fullName,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'[0-9]')),
                  LengthLimitingTextInputFormatter(50),
                ],
                validator: (value) => AppValidators.validateFullName(
                  value,
                  S.of(context).thisIsRequired,
                ),
                onSaved: (value) => name = value,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                hintText: S.of(context).phone,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                validator: (value) => AppValidators.validatePhone(
                  value,
                  S.of(context).thisIsRequired,
                ),
                onSaved: (value) => phone = value,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                decoration: _buildDropdownDecoration(
                  S.of(context).yourLocationInAssuit,
                ),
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
                  ),
                ),
                validator: (value) => AppValidators.validatePassword(
                  value,
                  S.of(context).thisIsRequired,
                ),
                onChanged: (value) => password = value,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                hintText: S.of(context).passwordConfirmation,
                obscureText: isConfirmObscure,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => isConfirmObscure = !isConfirmObscure),
                  icon: Icon(
                    isConfirmObscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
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
                isLoading: _isLoading,
                onPressed: _handleRegister,
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(S.of(context).alreadyHaveAccount),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/login'),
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