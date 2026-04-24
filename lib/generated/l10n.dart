// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Create New Account`
  String get createNewAccount {
    return Intl.message(
      'Create New Account',
      name: 'createNewAccount',
      desc: '',
      args: [],
    );
  }

  /// `Full Name`
  String get fullName {
    return Intl.message('Full Name', name: 'fullName', desc: '', args: []);
  }

  /// `Email`
  String get email {
    return Intl.message('Email', name: 'email', desc: '', args: []);
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Confirm Password`
  String get confirmPassword {
    return Intl.message(
      'Confirm Password',
      name: 'confirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get login {
    return Intl.message('Login', name: 'login', desc: '', args: []);
  }

  /// `Register`
  String get register {
    return Intl.message('Register', name: 'register', desc: '', args: []);
  }

  /// `Already have an account?`
  String get alreadyHaveAccount {
    return Intl.message(
      'Already have an account?',
      name: 'alreadyHaveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Change Password`
  String get changePassword {
    return Intl.message(
      'Change Password',
      name: 'changePassword',
      desc: '',
      args: [],
    );
  }

  /// `Send Reset Link`
  String get sendResetLink {
    return Intl.message(
      'Send Reset Link',
      name: 'sendResetLink',
      desc: '',
      args: [],
    );
  }

  /// `Remember your password?`
  String get rememberPassword {
    return Intl.message(
      'Remember your password?',
      name: 'rememberPassword',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your email to receive your verification code.`
  String get forgotPasswordHint {
    return Intl.message(
      'Please enter your email to receive your verification code.',
      name: 'forgotPasswordHint',
      desc: '',
      args: [],
    );
  }

  /// `Activation Code`
  String get activationcode {
    return Intl.message(
      'Activation Code',
      name: 'activationcode',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the activation code sent to your email.`
  String get enterActivationCode {
    return Intl.message(
      'Please enter the activation code sent to your email.',
      name: 'enterActivationCode',
      desc: '',
      args: [],
    );
  }

  /// `Send`
  String get send {
    return Intl.message('Send', name: 'send', desc: '', args: []);
  }

  /// `Resend Code`
  String get resendCode {
    return Intl.message('Resend Code', name: 'resendCode', desc: '', args: []);
  }

  /// `Create New Password`
  String get createNewPassword {
    return Intl.message(
      'Create New Password',
      name: 'createNewPassword',
      desc: '',
      args: [],
    );
  }

  /// `New Password`
  String get newPassword {
    return Intl.message(
      'New Password',
      name: 'newPassword',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `You do not have an account ?`
  String get Youdonothaveanaccount {
    return Intl.message(
      'You do not have an account ?',
      name: 'Youdonothaveanaccount',
      desc: '',
      args: [],
    );
  }

  /// `registration`
  String get registration {
    return Intl.message(
      'registration',
      name: 'registration',
      desc: '',
      args: [],
    );
  }

  /// `Forgot Password ?`
  String get forgotPassword {
    return Intl.message(
      'Forgot Password ?',
      name: 'forgotPassword',
      desc: '',
      args: [],
    );
  }

  /// `this is required`
  String get thisIsRequired {
    return Intl.message(
      'this is required',
      name: 'thisIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `welcome`
  String get welcome {
    return Intl.message('welcome', name: 'welcome', desc: '', args: []);
  }

  /// `Register Now`
  String get registerNow {
    return Intl.message(
      'Register Now',
      name: 'registerNow',
      desc: '',
      args: [],
    );
  }

  /// `libraries`
  String get libraries {
    return Intl.message('libraries', name: 'libraries', desc: '', args: []);
  }

  /// `asmaaAllahSquare`
  String get asmaaAllahSquare {
    return Intl.message(
      'asmaaAllahSquare',
      name: 'asmaaAllahSquare',
      desc: '',
      args: [],
    );
  }

  /// `station`
  String get station {
    return Intl.message('station', name: 'station', desc: '', args: []);
  }

  /// `fateh`
  String get fateh {
    return Intl.message('fateh', name: 'fateh', desc: '', args: []);
  }

  /// `hamraa`
  String get hamraa {
    return Intl.message('hamraa', name: 'hamraa', desc: '', args: []);
  }

  /// `assiut`
  String get assiut {
    return Intl.message('assiut', name: 'assiut', desc: '', args: []);
  }

  /// `area`
  String get area {
    return Intl.message('area', name: 'area', desc: '', args: []);
  }

  /// `phone`
  String get phone {
    return Intl.message('phone', name: 'phone', desc: '', args: []);
  }

  /// `ferial`
  String get ferial {
    return Intl.message('ferial', name: 'ferial', desc: '', args: []);
  }

  /// `mousna3Sayed`
  String get mousna3Sayed {
    return Intl.message(
      'mousna3Sayed',
      name: 'mousna3Sayed',
      desc: '',
      args: [],
    );
  }

  /// `governorateStreet`
  String get governorateStreet {
    return Intl.message(
      'governorateStreet',
      name: 'governorateStreet',
      desc: '',
      args: [],
    );
  }

  /// `passwordConfirmation`
  String get passwordConfirmation {
    return Intl.message(
      'passwordConfirmation',
      name: 'passwordConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `passwordNotMatch`
  String get passwordNotMatch {
    return Intl.message(
      'passwordNotMatch',
      name: 'passwordNotMatch',
      desc: '',
      args: [],
    );
  }

  /// `assiut`
  String get Assiut {
    return Intl.message('Assiut', name: 'Assiut', desc: '', args: []);
  }

  /// `your Location In Assuit`
  String get yourLocationInAssuit {
    return Intl.message(
      'your Location In Assuit',
      name: 'yourLocationInAssuit',
      desc: '',
      args: [],
    );
  }

  /// `forgotPasswordDescription`
  String get forgotPasswordDescription {
    return Intl.message(
      'forgotPasswordDescription',
      name: 'forgotPasswordDescription',
      desc: '',
      args: [],
    );
  }

  /// `enterYourEmail`
  String get enterYourEmail {
    return Intl.message(
      'enterYourEmail',
      name: 'enterYourEmail',
      desc: '',
      args: [],
    );
  }

  /// `sendCode`
  String get sendCode {
    return Intl.message('sendCode', name: 'sendCode', desc: '', args: []);
  }

  /// `otpVerification`
  String get otpVerification {
    return Intl.message(
      'otpVerification',
      name: 'otpVerification',
      desc: '',
      args: [],
    );
  }

  /// `otpHint`
  String get otpHint {
    return Intl.message('otpHint', name: 'otpHint', desc: '', args: []);
  }

  /// `verify`
  String get verify {
    return Intl.message('verify', name: 'verify', desc: '', args: []);
  }

  /// `didNotReceiveCode`
  String get didNotReceiveCode {
    return Intl.message(
      'didNotReceiveCode',
      name: 'didNotReceiveCode',
      desc: '',
      args: [],
    );
  }

  /// `resend`
  String get resend {
    return Intl.message('resend', name: 'resend', desc: '', args: []);
  }

  /// `createNewPasswordDescription`
  String get createNewPasswordDescription {
    return Intl.message(
      'createNewPasswordDescription',
      name: 'createNewPasswordDescription',
      desc: '',
      args: [],
    );
  }

  /// `resetPassword`
  String get resetPassword {
    return Intl.message(
      'resetPassword',
      name: 'resetPassword',
      desc: '',
      args: [],
    );
  }

  /// `passwordChangedTitle`
  String get passwordChangedTitle {
    return Intl.message(
      'passwordChangedTitle',
      name: 'passwordChangedTitle',
      desc: '',
      args: [],
    );
  }

  /// `passwordChangedDescription`
  String get passwordChangedDescription {
    return Intl.message(
      'passwordChangedDescription',
      name: 'passwordChangedDescription',
      desc: '',
      args: [],
    );
  }

  /// `backToLogin`
  String get backToLogin {
    return Intl.message('backToLogin', name: 'backToLogin', desc: '', args: []);
  }

  /// `homeServices`
  String get homeServices {
    return Intl.message(
      'homeServices',
      name: 'homeServices',
      desc: '',
      args: [],
    );
  }

  /// `educationalServices`
  String get educationalServices {
    return Intl.message(
      'educationalServices',
      name: 'educationalServices',
      desc: '',
      args: [],
    );
  }

  /// `healthServices`
  String get healthServices {
    return Intl.message(
      'healthServices',
      name: 'healthServices',
      desc: '',
      args: [],
    );
  }

  /// `accommodationServices`
  String get accommodationServices {
    return Intl.message(
      'accommodationServices',
      name: 'accommodationServices',
      desc: '',
      args: [],
    );
  }

  /// `services`
  String get services {
    return Intl.message('services', name: 'services', desc: '', args: []);
  }

  /// `points`
  String get points {
    return Intl.message('points', name: 'points', desc: '', args: []);
  }

  /// `settings`
  String get settings {
    return Intl.message('settings', name: 'settings', desc: '', args: []);
  }

  /// `language`
  String get language {
    return Intl.message('language', name: 'language', desc: '', args: []);
  }

  /// `homeServicesDesc`
  String get homeServicesDesc {
    return Intl.message(
      'homeServicesDesc',
      name: 'homeServicesDesc',
      desc: '',
      args: [],
    );
  }

  /// `educationalServicesDesc`
  String get educationalServicesDesc {
    return Intl.message(
      'educationalServicesDesc',
      name: 'educationalServicesDesc',
      desc: '',
      args: [],
    );
  }

  /// `healthServicesDesc`
  String get healthServicesDesc {
    return Intl.message(
      'healthServicesDesc',
      name: 'healthServicesDesc',
      desc: '',
      args: [],
    );
  }

  /// `accommodationServicesDesc`
  String get accommodationServicesDesc {
    return Intl.message(
      'accommodationServicesDesc',
      name: 'accommodationServicesDesc',
      desc: '',
      args: [],
    );
  }

  /// `comingSoon`
  String get comingSoon {
    return Intl.message('comingSoon', name: 'comingSoon', desc: '', args: []);
  }

  /// `logout`
  String get logout {
    return Intl.message('logout', name: 'logout', desc: '', args: []);
  }

  /// `loading`
  String get loading {
    return Intl.message('loading', name: 'loading', desc: '', args: []);
  }

  /// `Ok`
  String get ok {
    return Intl.message('ok', name: 'ok', desc: '', args: []);
  }

  /// `error`
  String get error {
    return Intl.message('error', name: 'error', desc: '', args: []);
  }

  /// `success`
  String get success {
    return Intl.message('success', name: 'success', desc: '', args: []);
  }

  /// `role`
  String get role {
    return Intl.message('role', name: 'role', desc: '', args: []);
  }

  /// `invalidCredentialsError`
  String get invalidCredentialsError {
    return Intl.message(
      'invalidCredentialsError',
      name: 'invalidCredentialsError',
      desc: '',
      args: [],
    );
  }

  /// `noInternetError`
  String get noInternetError {
    return Intl.message(
      'noInternetError',
      name: 'noInternetError',
      desc: '',
      args: [],
    );
  }

  /// `generalError`
  String get generalError {
    return Intl.message(
      'generalError',
      name: 'generalError',
      desc: '',
      args: [],
    );
  }

  /// `accountAlreadyExists`
  String get accountAlreadyExists {
    return Intl.message(
      'accountAlreadyExists',
      name: 'accountAlreadyExists',
      desc: '',
      args: [],
    );
  }

  /// `successLoginNow`
  String get successLoginNow {
    return Intl.message(
      'successLoginNow',
      name: 'successLoginNow',
      desc: '',
      args: [],
    );
  }

  /// `wordReport`
  String get wordReport {
    return Intl.message('wordReport', name: 'wordReport', desc: '', args: []);
  }

  /// `presentation`
  String get presentation {
    return Intl.message(
      'presentation',
      name: 'presentation',
      desc: '',
      args: [],
    );
  }

  /// `excel`
  String get excel {
    return Intl.message('excel', name: 'excel', desc: '', args: []);
  }

  /// `cvCreation`
  String get cvCreation {
    return Intl.message('cvCreation', name: 'cvCreation', desc: '', args: []);
  }

  /// `cleaning`
  String get cleaning {
    return Intl.message('cleaning', name: 'cleaning', desc: '', args: []);
  }

  /// `plumbing`
  String get plumbing {
    return Intl.message('plumbing', name: 'plumbing', desc: '', args: []);
  }

  /// `electricity`
  String get electricity {
    return Intl.message('electricity', name: 'electricity', desc: '', args: []);
  }

  /// `carpentry`
  String get carpentry {
    return Intl.message('carpentry', name: 'carpentry', desc: '', args: []);
  }

  /// `Booking`
  String get Booking {
    return Intl.message('Booking', name: 'Booking', desc: '', args: []);
  }

  /// `bookNow`
  String get bookNow {
    return Intl.message('bookNow', name: 'bookNow', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
