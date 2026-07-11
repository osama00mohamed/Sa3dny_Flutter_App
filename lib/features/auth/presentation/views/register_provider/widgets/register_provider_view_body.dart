import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sa3dny/core/constants/app_routes.dart';
import 'package:sa3dny/core/utils/app_validators.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/features/auth/data/datasource/auth_remote_datasource.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_button.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_logo_widget.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_text_field.dart';
import 'package:sa3dny/features/auth/presentation/views/pending_approval/pending_approval_view.dart';
import 'package:sa3dny/generated/l10n.dart';

class RegisterProviderViewBody extends StatefulWidget {
  const RegisterProviderViewBody({super.key});

  @override
  State<RegisterProviderViewBody> createState() =>
      _RegisterProviderViewBodyState();
}

class _RegisterProviderViewBodyState extends State<RegisterProviderViewBody> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String? name, phone, email, password, nationalId, bio;
  String? selectedGovernorate;
  String? selectedLocation;
  String? selectedServiceCategory;
  String? selectedService;
  File? _nationalIdImage;
  String? _nationalIdBase64;

  bool isObscure = true;
  bool isConfirmObscure = true;
  bool _isLoading = false;


  void _onCategoryChanged(String? value) {
    setState(() {
      selectedServiceCategory = value;
      selectedService = null;
      selectedGovernorate = null;
      selectedLocation = null;

      if (value == 'Home Services') {
        selectedGovernorate = 'Assiut'; 
      }
    });
  }

  // ── Image Picker ───────────────────────────────────────────────────────────
  Future<void> _pickNationalIdImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _nationalIdImage = File(picked.path);
      _nationalIdBase64 = base64Encode(bytes);
    });
  }

  // ── Snackbar ───────────────────────────────────────────────────────────────
  void _showSnackBar(String message, {bool isError = true}) {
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
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError
            ? Colors.red.shade800
            : const Color(0xFF007052),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ── Submit ─────────────────────────────────────────────────────────────────
  Future<void> _handleRegisterProvider() async {
    if (!formKey.currentState!.validate()) return;
    if (_nationalIdBase64 == null) {
      _showSnackBar(S.of(context).uploadNationalId);
      return;
    }
    formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      await AuthRemoteDatasource().registerProvider(
        name: name!.trim(),
        phone: phone!.trim(),
        email: email!.trim(),
        password: password!,
        confirmPassword: password!,
        nationalId: nationalId!.trim(),
        governorateName: selectedGovernorate ?? 'Assiut', 
        locationName: selectedLocation ?? '', 
        serviceCategoryName: selectedServiceCategory!, 
        serviceName: selectedService!, 
        nationalIdImageBase64: _nationalIdBase64!,
        bio: bio?.trim(),
      );

      if (!mounted) return;

      await TokenStorage.savePendingProviderEmail(email!.trim());

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PendingApprovalView(email: email!.trim()),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      String errorMessage;
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        errorMessage = S.of(context).noInternetError;
      } else if (e.response?.statusCode == 409) {
        errorMessage = S.of(context).accountAlreadyExists;
      } else {
        errorMessage =
            e.response?.data?['message'] ??
            S.of(context).invalidCredentialsError;
      }
      _showSnackBar(errorMessage);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(S.of(context).generalError);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Dropdown decoration ────────────────────────────────────────────────────
  InputDecoration _dropdownDecoration(String hint) => InputDecoration(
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

  @override
  Widget build(BuildContext context) {
    // Moved lists into build method to safely utilize localized S.of(context) context parameters
    final Map<String, List<Map<String, String>>> servicesByCategoryId = {
      'Home Services': [
        {'id': 'Cleaning', 'label': S.of(context).cleaning},
        {'id': 'Plumbing', 'label': S.of(context).plumbing},
        {'id': 'Electricity', 'label': S.of(context).electricity},
        {'id': 'Carpentry', 'label': S.of(context).carpentry},
      ],
      'Educational Services': [
        {'id': 'Word / Report', 'label': S.of(context).wordReport},
        {'id': 'Presentation', 'label': S.of(context).presentation},
        {'id': 'Excel', 'label': S.of(context).excel},
        {'id': 'CV Creation', 'label': S.of(context).cvCreation},
      ],
    };

    final List<Map<String, String>> allGovernorates = [
      {'id': 'Cairo', 'label': S.of(context).cairo},
      {'id': 'Giza', 'label': S.of(context).giza},
      {'id': 'Alexandria', 'label': S.of(context).alexandria},
      {'id': 'Assiut', 'label': S.of(context).assiut},
      {'id': 'Aswan', 'label': S.of(context).aswan},
      {'id': 'Luxor', 'label': S.of(context).luxor},
      {'id': 'Sohag', 'label': S.of(context).sohag},
      {'id': 'Qena', 'label': S.of(context).qena},
      {'id': 'Minya', 'label': S.of(context).minya},
      {'id': 'Beni Suef', 'label': S.of(context).beniSuef},
      {'id': 'Fayoum', 'label': S.of(context).fayoum},
      {'id': 'Dakahlia', 'label': S.of(context).dakahlia},
      {'id': 'Sharqia', 'label': S.of(context).sharqia},
      {'id': 'Gharbia', 'label': S.of(context).gharbia},
      {'id': 'Monufia', 'label': S.of(context).monufia},
      {'id': 'Qalyubia', 'label': S.of(context).qalyubia},
      {'id': 'Kafr El Sheikh', 'label': S.of(context).kafrElSheikh},
      {'id': 'Beheira', 'label': S.of(context).beheira},
      {'id': 'Damietta', 'label': S.of(context).damietta},
      {'id': 'Port Said', 'label': S.of(context).portSaid},
      {'id': 'Ismailia', 'label': S.of(context).ismailia},
      {'id': 'Suez', 'label': S.of(context).suez},
      {'id': 'North Sinai', 'label': S.of(context).northSinai},
      {'id': 'South Sinai', 'label': S.of(context).southSinai},
      {'id': 'Red Sea', 'label': S.of(context).redSea},
      {'id': 'New Valley', 'label': S.of(context).newValley},
      {'id': 'Matruh', 'label': S.of(context).matruh},
    ];

    final List<Map<String, String>> locations = [
      {'id': 'Ferial', 'name': S.of(context).ferial},
      {'id': 'Mousna3 Sayed', 'name': S.of(context).mousna3Sayed},
      {'id': 'Governorate Street', 'name': S.of(context).governorateStreet},
      {'id': 'Libraries', 'name': S.of(context).libraries},
      {'id': 'Asmaa Allah Square', 'name': S.of(context).asmaaAllahSquare},
      {'id': 'Station', 'name': S.of(context).station},
      {'id': 'Fateh', 'name': S.of(context).fateh},
      {'id': 'Hamraa', 'name': S.of(context).hamraa},
    ];

    final services = selectedServiceCategory != null
        ? (servicesByCategoryId[selectedServiceCategory] ?? [])
        : <Map<String, String>>[];

    final isHomeServices = selectedServiceCategory == 'Home Services';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              const CustomLogoWidget(height: 100),
              const SizedBox(height: 8),

              Text(
                S.of(context).registerAsProvider,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF007052),
                ),
              ),
              const SizedBox(height: 20),

             
              CustomTextField(
                hintText: S.of(context).fullName,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'[0-9]')),
                  LengthLimitingTextInputFormatter(50),
                ],
                validator: (v) => AppValidators.validateFullName(
                  v,
                  S.of(context).thisIsRequired,
                ),
                onSaved: (v) => name = v,
              ),
              const SizedBox(height: 16),

            
              CustomTextField(
                hintText: S.of(context).phone,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                validator: (v) => AppValidators.validatePhone(
                  v,
                  S.of(context).thisIsRequired,
                ),
                onSaved: (v) => phone = v,
              ),
              const SizedBox(height: 16),

              
              CustomTextField(
                hintText: S.of(context).email,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => AppValidators.validateEmail(
                  v,
                  S.of(context).thisIsRequired,
                ),
                onSaved: (v) => email = v,
              ),
              const SizedBox(height: 16),

              
              CustomTextField(
                hintText: S.of(context).nationalId,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(14),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return S.of(context).thisIsRequired;
                  }
                  if (v.length != 14) return S.of(context).thisIsRequired;
                  return null;
                },
                onSaved: (v) => nationalId = v,
              ),
              const SizedBox(height: 16),

              
              DropdownButtonFormField<String>(
                decoration: _dropdownDecoration(S.of(context).serviceCategory),
                value: selectedServiceCategory,
                items: [
                  DropdownMenuItem(
                    value: 'Home Services',
                    child: Text(S.of(context).homeServices),
                  ),
                  DropdownMenuItem(
                    value: 'Educational Services',
                    child: Text(S.of(context).educationalServices),
                  ),
                ],
                onChanged: _onCategoryChanged,
                validator: (v) =>
                    v == null ? S.of(context).thisIsRequired : null,
              ),
              const SizedBox(height: 16),

             
              if (selectedServiceCategory != null) ...[
                DropdownButtonFormField<String>(
                  decoration: _dropdownDecoration(S.of(context).serviceName),
                  value: selectedService,
                  items: services
                      .map(
                        (s) => DropdownMenuItem(
                          value: s['id'], 
                          child: Text(s['label']!), 
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => selectedService = v),
                  onSaved: (v) => selectedService = v,
                  validator: (v) =>
                      v == null ? S.of(context).thisIsRequired : null,
                ),
                const SizedBox(height: 16),
              ],

              
              if (selectedServiceCategory != null) ...[
                isHomeServices
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F8F9),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE8ECF4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: Color(0xFF007052),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              S.of(context).assiut,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Colors.black87,
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.lock_outline,
                              color: Colors.grey,
                              size: 18,
                            ),
                          ],
                        ),
                      )
                    : DropdownButtonFormField<String>(
                        decoration: _dropdownDecoration(
                          S.of(context).governorate,
                        ),
                        value: selectedGovernorate,
                        items: allGovernorates
                            .map(
                              (g) => DropdownMenuItem(
                                value: g['id'], 
                                child: Text(g['label']!), 
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => selectedGovernorate = v),
                        onSaved: (v) => selectedGovernorate = v,
                        validator: (v) =>
                            v == null ? S.of(context).thisIsRequired : null,
                      ),
                const SizedBox(height: 16),
              ],

              
              if (selectedServiceCategory != null) ...[
                DropdownButtonFormField<String>(
                  decoration: _dropdownDecoration(
                    S.of(context).yourLocationInAssuit,
                  ),
                  value: selectedLocation,
                  items: locations
                      .map((l) => DropdownMenuItem(
                            value: l['id'], 
                            child: Text(l['name']!), 
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => selectedLocation = v),
                  onSaved: (v) => selectedLocation = v,
                  validator: (v) =>
                      v == null ? S.of(context).thisIsRequired : null,
                ),
                const SizedBox(height: 16),
              ],

           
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
                validator: (v) => AppValidators.validatePassword(
                  v,
                  S.of(context).thisIsRequired,
                ),
                onChanged: (v) => password = v,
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
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return S.of(context).thisIsRequired;
                  }
                  if (v != password) return S.of(context).passwordNotMatch;
                  return null;
                },
              ),
              const SizedBox(height: 16),

           
              CustomTextField(
                hintText: S.of(context).bioHint,
                maxLines: 3,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return S.of(context).bioRequiredError;
                  }
                  return null;
                },
                onSaved: (v) => bio = v,
              ),
              const SizedBox(height: 16),

              
              _buildImagePicker(),
              const SizedBox(height: 32),

              
              CustomButton(
                text: S.of(context).registerAsProvider,
                isLoading: _isLoading,
                onPressed: _handleRegisterProvider,
              ),
              const SizedBox(height: 16),

              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(S.of(context).alreadyHaveAccount),
                  TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      AppRoutes.login,
                    ),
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

  // ── Image Picker Widget ────────────────────────────────────────────────────
  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickNationalIdImage,
      child: Container(
        width: double.infinity,
        height: _nationalIdImage != null ? 160 : 100,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8F9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _nationalIdBase64 == null
                ? const Color(0xFFE8ECF4)
                : const Color(0xFF007052),
            width: 1.5,
          ),
        ),
        child: _nationalIdImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(_nationalIdImage!, fit: BoxFit.cover),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.upload_rounded,
                    size: 36,
                    color: Color(0xFF007052),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    S.of(context).uploadNationalId,
                    style: const TextStyle(
                      color: Color(0xFF007052),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}