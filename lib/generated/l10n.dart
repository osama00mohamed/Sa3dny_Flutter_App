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

  /// `sentSuccessfully`
  String get sentSuccessfully {
    return Intl.message(
      'sentSuccessfully',
      name: 'sentSuccessfully',
      desc: '',
      args: [],
    );
  }

  /// `requestFailed`
  String get requestFailed {
    return Intl.message(
      'requestFailed',
      name: 'requestFailed',
      desc: '',
      args: [],
    );
  }

  /// `requestService`
  String get requestService {
    return Intl.message(
      'requestService',
      name: 'requestService',
      desc: '',
      args: [],
    );
  }

  /// `description`
  String get description {
    return Intl.message('description', name: 'description', desc: '', args: []);
  }

  /// `whatServiceDoYouNeed`
  String get whatServiceDoYouNeed {
    return Intl.message(
      'whatServiceDoYouNeed',
      name: 'whatServiceDoYouNeed',
      desc: '',
      args: [],
    );
  }

  /// `enterDescription`
  String get enterDescription {
    return Intl.message(
      'enterDescription',
      name: 'enterDescription',
      desc: '',
      args: [],
    );
  }

  /// `enterAddress`
  String get enterAddress {
    return Intl.message(
      'enterAddress',
      name: 'enterAddress',
      desc: '',
      args: [],
    );
  }

  /// `enterPhone`
  String get enterPhone {
    return Intl.message('enterPhone', name: 'enterPhone', desc: '', args: []);
  }

  /// `whereIsTheServiceLocation`
  String get whereIsTheServiceLocation {
    return Intl.message(
      'whereIsTheServiceLocation',
      name: 'whereIsTheServiceLocation',
      desc: '',
      args: [],
    );
  }

  /// `address`
  String get address {
    return Intl.message('address', name: 'address', desc: '', args: []);
  }

  /// `whatDoYouNeedExactly`
  String get whatDoYouNeedExactly {
    return Intl.message(
      'whatDoYouNeedExactly',
      name: 'whatDoYouNeedExactly',
      desc: '',
      args: [],
    );
  }

  /// `selectedService`
  String get selectedService {
    return Intl.message(
      'selectedService',
      name: 'selectedService',
      desc: '',
      args: [],
    );
  }

  ///`phoneNumber`
  String get phoneNumber {
    return Intl.message('phoneNumber', name: 'phoneNumber', desc: '', args: []);
  }

  /// `confirmRequest`
  String get confirmRequest {
    return Intl.message(
      'confirmRequest',
      name: 'confirmRequest',
      desc: '',
      args: [],
    );
  }

  /// `numberToContactYou`
  String get numberToContactYou {
    return Intl.message(
      'numberToContactYou',
      name: 'numberToContactYou',
      desc: '',
      args: [],
    );
  }

  /// `personal_info`
  String get personal_info {
    return Intl.message(
      'personal_info',
      name: 'personal_info',
      desc: '',
      args: [],
    );
  }

  /// `name`
  String get name {
    return Intl.message('name', name: 'name', desc: '', args: []);
  }

  /// `price`
  String get price {
    return Intl.message('price', name: 'price', desc: '', args: []);
  }

  /// `payment_success`
  String get payment_success {
    return Intl.message(
      'payment_success',
      name: 'payment_success',
      desc: '',
      args: [],
    );
  }

  /// `chat_with_provider`
  String get chat_with_provider {
    return Intl.message(
      'chat_with_provider',
      name: 'chat_with_provider',
      desc: '',
      args: [],
    );
  }

  /// `languageCode`
  String get languageCode {
    return Intl.message(
      'languageCode',
      name: 'languageCode',
      desc: '',
      args: [],
    );
  }

  /// `Offer accepted successfully`
  String get offer_accepted_success {
    return Intl.message(
      'Offer accepted successfully',
      name: 'offer_accepted_success',
      desc: '',
      args: [],
    );
  }

  /// `Error accepting offer`
  String get error_accepting_offer {
    return Intl.message(
      'Error accepting offer',
      name: 'error_accepting_offer',
      desc: '',
      args: [],
    );
  }

  /// `Accept Offer`
  String get accept_offer {
    return Intl.message(
      'Accept Offer',
      name: 'accept_offer',
      desc: '',
      args: [],
    );
  }

  /// `Open Chat`
  String get open_chat {
    return Intl.message('Open Chat', name: 'open_chat', desc: '', args: []);
  }

  /// `Confirm Offer`
  String get confirm_offer_title {
    return Intl.message(
      'Confirm Offer',
      name: 'confirm_offer_title',
      desc: '',
      args: [],
    );
  }

  /// `Do you agree to the offer for`
  String get confirm_offer_msg {
    return Intl.message(
      'Do you agree to the offer for',
      name: 'confirm_offer_msg',
      desc: '',
      args: [],
    );
  }

  /// `New Offer`
  String get new_offer {
    return Intl.message('New Offer', name: 'new_offer', desc: '', args: []);
  }

  /// `Approved`
  String get approved {
    return Intl.message('Approved', name: 'approved', desc: '', args: []);
  }

  /// `Paid`
  String get paid {
    return Intl.message('Paid', name: 'paid', desc: '', args: []);
  }

  /// `Pending`
  String get pending {
    return Intl.message('Pending', name: 'pending', desc: '', args: []);
  }

  /// `Connected`
  String get connected {
    return Intl.message('Connected', name: 'connected', desc: '', args: []);
  }

  /// `Awaiting Payment`
  String get awaiting_payment {
    return Intl.message(
      'Awaiting Payment',
      name: 'awaiting_payment',
      desc: '',
      args: [],
    );
  }

  /// `No messages yet, start chatting!`
  String get no_messages_yet {
    return Intl.message(
      'No messages yet, start chatting!',
      name: 'no_messages_yet',
      desc: '',
      args: [],
    );
  }

  /// `Chat locked until payment`
  String get chat_locked_payment {
    return Intl.message(
      'Chat locked until payment',
      name: 'chat_locked_payment',
      desc: '',
      args: [],
    );
  }

  /// `Failed to send message`
  String get send_message_fail {
    return Intl.message(
      'Failed to send message',
      name: 'send_message_fail',
      desc: '',
      args: [],
    );
  }

  /// `Payment failed`
  String get payment_failed {
    return Intl.message(
      'Payment failed',
      name: 'payment_failed',
      desc: '',
      args: [],
    );
  }

  /// `Pay to activate chat with the provider`
  String get must_pay_to_chat {
    return Intl.message(
      'Pay to activate chat with the provider',
      name: 'must_pay_to_chat',
      desc: '',
      args: [],
    );
  }

  /// `Type a message...`
  String get type_message {
    return Intl.message(
      'Type a message...',
      name: 'type_message',
      desc: '',
      args: [],
    );
  }

  /// `Chat locked`
  String get chat_locked {
    return Intl.message('Chat locked', name: 'chat_locked', desc: '', args: []);
  }

  /// `Price Offer`
  String get price_offer {
    return Intl.message('Price Offer', name: 'price_offer', desc: '', args: []);
  }

  /// `EGP`
  String get egp {
    return Intl.message('EGP', name: 'egp', desc: '', args: []);
  }

  /// `No requests found`
  String get no_requests_found {
    return Intl.message(
      'No requests found',
      name: 'no_requests_found',
      desc: '',
      args: [],
    );
  }

  /// `Yes`
  String get yes {
    return Intl.message('Yes', name: 'yes', desc: '', args: []);
  }

  /// `No`
  String get no {
    return Intl.message('No', name: 'no', desc: '', args: []);
  }

  ///`no_offer_to_accept`
  String get no_offer_to_accept {
    return Intl.message(
      'No offer to accept',
      name: 'no_offer_to_accept',
      desc: '',
      args: [],
    );
  }

  ///`pay_now`
  String get pay_now {
    return Intl.message('Pay Now', name: 'pay_now', desc: '', args: []);
  }

  ///`awaiting_admin_approval`
  String get awaiting_admin_approval {
    return Intl.message(
      'Awaiting Admin Approval',
      name: 'awaiting_admin_approval',
      desc: '',
      args: [],
    );
  }

  ///ّ`completed`
  String get completed {
    return Intl.message('Completed', name: 'completed', desc: '', args: []);
  }

  ///`payment_rejected_retry`
  String get payment_rejected_retry {
    return Intl.message(
      'Payment Rejected - Retry',
      name: 'payment_rejected_retry',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Payment`
  String get confirm_payment {
    return Intl.message(
      'Confirm Payment',
      name: 'confirm_payment',
      desc: '',
      args: [],
    );
  }

  /// `Wallet Number (Vodafone Cash)`
  String get wallet_number_label {
    return Intl.message(
      'Wallet Number (Vodafone Cash)',
      name: 'wallet_number_label',
      desc: '',
      args: [],
    );
  }

  /// `Click here to transfer via Instapay directly`
  String get instapay_hint {
    return Intl.message(
      'Click here to transfer via Instapay directly',
      name: 'instapay_hint',
      desc: '',
      args: [],
    );
  }

  /// `Upload payment receipt screenshot`
  String get upload_screenshot_hint {
    return Intl.message(
      'Upload payment receipt screenshot',
      name: 'upload_screenshot_hint',
      desc: '',
      args: [],
    );
  }

  /// `Submit for Review`
  String get submit_for_review {
    return Intl.message(
      'Submit for Review',
      name: 'submit_for_review',
      desc: '',
      args: [],
    );
  }

  /// `Please select a payment receipt image`
  String get error_pick_image {
    return Intl.message(
      'Please select a payment receipt image',
      name: 'error_pick_image',
      desc: '',
      args: [],
    );
  }

  /// `Sent Successfully`
  String get payment_sent_title {
    return Intl.message(
      'Sent Successfully',
      name: 'payment_sent_title',
      desc: '',
      args: [],
    );
  }

  /// `Payment receipt sent. Admin will review it and open the chat shortly.`
  String get payment_sent_msg {
    return Intl.message(
      'Payment receipt sent. Admin will review it and open the chat shortly.',
      name: 'payment_sent_msg',
      desc: '',
      args: [],
    );
  }

  ///`auto_refresh_hint`
  String get auto_refresh_hint {
    return Intl.message(
      'Auto-refreshing offers...',
      name: 'auto_refresh_hint',
      desc: '',
      args: [],
    );
  }

  ///`accept_offer_note`
  String get accept_offer_note {
    return Intl.message(
      'Note: Accepting an offer will connect you with the provider and open the chat.',
      name: 'accept_offer_note',
      desc: '',
      args: [],
    );
  }

  ///`payment_methods`
  String get payment_methods {
    return Intl.message(
      'Payment Methods',
      name: 'payment_methods',
      desc: '',
      args: [],
    );
  }

  ///`sender_phone_label`
  String get sender_phone_label {
    return Intl.message(
      'Sender Phone Number',
      name: 'sender_phone_label',
      desc: '',
      args: [],
    );
  }

  ///`sender_phone_hint`
  String get sender_phone_hint {
    return Intl.message(
      'Enter the phone number used for payment',
      name: 'sender_phone_hint',
      desc: '',
      args: [],
    );
  }

  ///`pick_image_label`
  String get pick_image_label {
    return Intl.message(
      'Pick Image',
      name: 'pick_image_label',
      desc: '',
      args: [],
    );
  }

  ///`required_amount`
  String get required_amount {
    return Intl.message(
      'Required Amount',
      name: 'required_amount',
      desc: '',
      args: [],
    );
  }

  ///`points_on_submit`
  String get points_on_submit {
    return Intl.message(
      'You will earn points upon submitting payment proof',
      name: 'points_on_submit',
      desc: '',
      args: [],
    );
  }

  ///`points_awarded_payment`
  String get points_awarded_payment {
    return Intl.message(
      'Points awarded after payment is confirmed',
      name: 'points_awarded_payment',
      desc: '',
      args: [],
    );
  }

  ///`cannot_open_link`
  String get cannot_open_link {
    return Intl.message(
      'Cannot open link',
      name: 'cannot_open_link',
      desc: '',
      args: [],
    );
  }

  ///`membership_level`
  String get membership_level {
    return Intl.message(
      'Membership Level',
      name: 'membership_level',
      desc: '',
      args: [],
    );
  }

  ///`points_wallet_label`
  String get points_wallet_label {
    return Intl.message(
      'Points Wallet',
      name: 'points_wallet_label',
      desc: '',
      args: [],
    );
  }

  ///`pts_label`
  String get pts_label {
    return Intl.message('pts', name: 'pts_label', desc: '', args: []);
  }

  ///`pts_remaining`
  String get pts_remaining {
    return Intl.message(
      'pts remaining',
      name: 'pts_remaining',
      desc: '',
      args: [],
    );
  }

  ///`max_tier_reached`
  String get max_tier_reached {
    return Intl.message(
      'You have reached the maximum tier',
      name: 'max_tier_reached',
      desc: '',
      args: [],
    );
  }

  ///`next_level`
  String get next_level {
    return Intl.message('Next Level', name: 'next_level', desc: '', args: []);
  }

  ///`points_earn_hint`
  String get points_earn_hint {
    return Intl.message(
      'Earn points by completing services and submitting payment proof',
      name: 'points_earn_hint',
      desc: '',
      args: [],
    );
  }

  /// `Attach File`
  String get attach_file {
    return Intl.message('Attach File', name: 'attach_file', desc: '', args: []);
  }

  /// `Gallery`
  String get gallery {
    return Intl.message('Gallery', name: 'gallery', desc: '', args: []);
  }

  /// `Document`
  String get document {
    return Intl.message('Document', name: 'document', desc: '', args: []);
  }

  /// `File`
  String get file {
    return Intl.message('File', name: 'file', desc: '', args: []);
  }

  /// `Tap to download`
  String get tap_to_download {
    return Intl.message(
      'Tap to download',
      name: 'tap_to_download',
      desc: '',
      args: [],
    );
  }

  /// `Downloading file...`
  String get downloading_file {
    return Intl.message(
      'Downloading file...',
      name: 'downloading_file',
      desc: '',
      args: [],
    );
  }

  /// `Download failed, please try again`
  String get download_failed {
    return Intl.message(
      'Download failed, please try again',
      name: 'download_failed',
      desc: '',
      args: [],
    );
  }

  /// `Uploading file...`
  String get uploading_file {
    return Intl.message(
      'Uploading file...',
      name: 'uploading_file',
      desc: '',
      args: [],
    );
  }

  /// `Chat has been closed by admin`
  String get chat_closed_by_admin {
    return Intl.message(
      'Chat has been closed by admin',
      name: 'chat_closed_by_admin',
      desc: '',
      args: [],
    );
  }

  /// `You will earn 10 points after admin approves your payment`
  String get points_after_admin {
    return Intl.message(
      'You will earn 10 points after admin approves your payment',
      name: 'points_after_admin',
      desc: '',
      args: [],
    );
  }

  String get becomeProvider {
    return Intl.message(
      'Become a Provider',
      name: 'becomeProvider',
      desc: '',
      args: [],
    );
  }

  String get registerAsProvider {
    return Intl.message(
      'Register as Provider',
      name: 'registerAsProvider',
      desc: '',
      args: [],
    );
  }

  String get nationalId {
    return Intl.message(
      'National ID Number',
      name: 'nationalId',
      desc: '',
      args: [],
    );
  }

  String get governorate {
    return Intl.message('Governorate', name: 'governorate', desc: '', args: []);
  }

  String get serviceCategory {
    return Intl.message(
      'Service Category',
      name: 'serviceCategory',
      desc: '',
      args: [],
    );
  }

  String get serviceName {
    return Intl.message(
      'Service Name',
      name: 'serviceName',
      desc: '',
      args: [],
    );
  }

  String get nationalIdImage {
    return Intl.message(
      'National ID Image',
      name: 'nationalIdImage',
      desc: '',
      args: [],
    );
  }

  String get uploadNationalId {
    return Intl.message(
      'Upload ID Image',
      name: 'uploadNationalId',
      desc: '',
      args: [],
    );
  }

  String get bio {
    return Intl.message('Bio', name: 'bio', desc: '', args: []);
  }

  String get pendingApprovalTitle {
    return Intl.message(
      'Pending Approval',
      name: 'pendingApprovalTitle',
      desc: '',
      args: [],
    );
  }

  String get pendingApprovalMessage {
    return Intl.message(
      'Registered successfully! Your request will be reviewed by the admin and you will be notified upon acceptance.',
      name: 'pendingApprovalMessage',
      desc: '',
      args: [],
    );
  }

  String get waitingForAdmin {
    return Intl.message(
      'Reviewing your request...',
      name: 'waitingForAdmin',
      desc: '',
      args: [],
    );
  }

  String get approvedMessage {
    return Intl.message(
      'Your request has been approved! You can now log in.',
      name: 'approvedMessage',
      desc: '',
      args: [],
    );
  }

  String get cairo => Intl.message('Cairo', name: 'cairo', desc: '', args: []);
  String get giza => Intl.message('Giza', name: 'giza', desc: '', args: []);
  String get alexandria =>
      Intl.message('Alexandria', name: 'alexandria', desc: '', args: []);
  String get aswan => Intl.message('Aswan', name: 'aswan', desc: '', args: []);
  String get luxor => Intl.message('Luxor', name: 'luxor', desc: '', args: []);
  String get sohag => Intl.message('Sohag', name: 'sohag', desc: '', args: []);
  String get qena => Intl.message('Qena', name: 'qena', desc: '', args: []);
  String get minya => Intl.message('Minya', name: 'minya', desc: '', args: []);
  String get beniSuef =>
      Intl.message('Beni Suef', name: 'beniSuef', desc: '', args: []);
  String get fayoum =>
      Intl.message('Fayoum', name: 'fayoum', desc: '', args: []);
  String get dakahlia =>
      Intl.message('Dakahlia', name: 'dakahlia', desc: '', args: []);
  String get sharqia =>
      Intl.message('Sharqia', name: 'sharqia', desc: '', args: []);
  String get gharbia =>
      Intl.message('Gharbia', name: 'gharbia', desc: '', args: []);
  String get monufia =>
      Intl.message('Monufia', name: 'monufia', desc: '', args: []);
  String get qalyubia =>
      Intl.message('Qalyubia', name: 'qalyubia', desc: '', args: []);
  String get kafrElSheikh =>
      Intl.message('Kafr El Sheikh', name: 'kafrElSheikh', desc: '', args: []);
  String get beheira =>
      Intl.message('Beheira', name: 'beheira', desc: '', args: []);
  String get damietta =>
      Intl.message('Damietta', name: 'damietta', desc: '', args: []);
  String get portSaid =>
      Intl.message('Port Said', name: 'portSaid', desc: '', args: []);
  String get ismailia =>
      Intl.message('Ismailia', name: 'ismailia', desc: '', args: []);
  String get suez => Intl.message('Suez', name: 'suez', desc: '', args: []);
  String get northSinai =>
      Intl.message('North Sinai', name: 'northSinai', desc: '', args: []);
  String get southSinai =>
      Intl.message('South Sinai', name: 'southSinai', desc: '', args: []);
  String get redSea =>
      Intl.message('Red Sea', name: 'redSea', desc: '', args: []);
  String get newValley =>
      Intl.message('New Valley', name: 'newValley', desc: '', args: []);
  String get matruh =>
      Intl.message('Matruh', name: 'matruh', desc: '', args: []);
  String get bioHint {
    return Intl.message(
      'Write a brief description about yourself and your services.',
      name: 'bioHint',
      desc: '',
      args: [],
    );
  }

  String get bioRequiredError {
    return Intl.message(
      'Bio is required',
      name: 'bioRequiredError',
      desc: '',
      args: [],
    );
  }

  String get approvedTitle {
    return Intl.message('Approved', name: 'approvedTitle', desc: '', args: []);
  }

  String get loginNow {
    return Intl.message('Login Now', name: 'loginNow', desc: '', args: []);
  }

  String get pressAgainToExit {
    return Intl.message(
      'Press again to exit',
      name: 'pressAgainToExit',
      desc: '',
      args: [],
    );
  }

  String get dashboard {
    return Intl.message('Dashboard', name: 'dashboard', desc: '', args: []);
  }

  String get messages {
    return Intl.message('Messages', name: 'messages', desc: '', args: []);
  }

  String get booking {
    return Intl.message('Booking', name: 'booking', desc: '', args: []);
  }

  String get sendOffer {
    return Intl.message('Send Offer', name: 'sendOffer', desc: '', args: []);
  }

  String get editOffer {
    return Intl.message('Edit Offer', name: 'editOffer', desc: '', args: []);
  }

  String get myOffer {
    return Intl.message('My Offer', name: 'myOffer', desc: '', args: []);
  }

  String get enterPrice {
    return Intl.message('Enter Price', name: 'enterPrice', desc: '', args: []);
  }

  String get offerSentSuccess {
    return Intl.message(
      'Offer sent successfully',
      name: 'offerSentSuccess',
      desc: '',
      args: [],
    );
  }

  String get noRequestsAvailable {
    return Intl.message(
      'No requests available',
      name: 'noRequestsAvailable',
      desc: '',
      args: [],
    );
  }

  String get noMessages {
    return Intl.message('No messages', name: 'noMessages', desc: '', args: []);
  }

  String get noBookings {
    return Intl.message('No bookings', name: 'noBookings', desc: '', args: []);
  }

  String get totalOffers {
    return Intl.message(
      'Total Offers',
      name: 'totalOffers',
      desc: '',
      args: [],
    );
  }

  String get rating {
    return Intl.message('Rating', name: 'rating', desc: '', args: []);
  }

  String get closed {
    return Intl.message('Closed', name: 'closed', desc: '', args: []);
  }

  String get statusHasOffers {
    return Intl.message(
      'Has Offers',
      name: 'statusHasOffers',
      desc: '',
      args: [],
    );
  }

  String get statusChatOpen {
    return Intl.message(
      'Chat Open',
      name: 'statusChatOpen',
      desc: '',
      args: [],
    );
  }

  String get statusChatClosed {
    return Intl.message(
      'Chat Closed',
      name: 'statusChatClosed',
      desc: '',
      args: [],
    );
  }

  String get statusPaymentSubmitted {
    return Intl.message(
      'Payment Submitted',
      name: 'statusPaymentSubmitted',
      desc: '',
      args: [],
    );
  }

  String get statusCompleted {
    return Intl.message(
      'Completed',
      name: 'statusCompleted',
      desc: '',
      args: [],
    );
  }

  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  String get requestAdditionalPayment {
    return Intl.message(
      'Request Additional Payment',
      name: 'requestAdditionalPayment',
      desc: '',
      args: [],
    );
  }

  String get requestAdditionalPaymentDesc {
    return Intl.message(
      'Chat will be closed until the customer pays',
      name: 'requestAdditionalPaymentDesc',
      desc: '',
      args: [],
    );
  }

  String get enterAmount {
    return Intl.message(
      'Enter Amount',
      name: 'enterAmount',
      desc: '',
      args: [],
    );
  }

  String get sendPaymentRequest {
    return Intl.message(
      'Send Payment Request',
      name: 'sendPaymentRequest',
      desc: '',
      args: [],
    );
  }

  String get paymentRequestSent {
    return Intl.message(
      'Payment request sent successfully',
      name: 'paymentRequestSent',
      desc: '',
      args: [],
    );
  }

  String get awaitingPaymentFromCustomer {
    return Intl.message(
      'Awaiting customer payment',
      name: 'awaitingPaymentFromCustomer',
      desc: '',
      args: [],
    );
  }

  String get paymentRequestedTitle {
    return Intl.message(
      'Additional Payment Requested',
      name: 'paymentRequestedTitle',
      desc: '',
      args: [],
    );
  }

  String get additional_amount {
    return Intl.message(
      'Additional amount',
      name: 'additional_amount',
      desc: '',
      args: [],
    );
  }

  String get additional_payment_done {
    return Intl.message(
      'Additional payment submitted successfully',
      name: 'additional_payment_done',
      desc: '',
      args: [],
    );
  }

  String get awaiting_additional_payment_approval {
    return Intl.message(
      'Awaiting additional payment approval',
      name: 'awaiting_additional_payment_approval',
      desc: '',
      args: [],
    );
  }

  String get open_chat_for_payment {
    return Intl.message(
      'Open chat for payment',
      name: 'open_chat_for_payment',
      desc: '',
      args: [],
    );
  }

  String get tap_to_pay_now {
    return Intl.message(
      'Tap to pay now',
      name: 'tap_to_pay_now',
      desc: '',
      args: [],
    );
  }

  String get send_image {
    return Intl.message('Send Image', name: 'send_image', desc: '', args: []);
  }
  String get send_file {
    return Intl.message('Send File', name: 'send_file', desc: '', args: []);
  }
  String get notifications {
    return Intl.message('Notifications', name: 'notifications', desc: '', args: []);
  }
  String get noNotifications {
    return Intl.message('No notifications', name: 'noNotifications', desc: '', args: []);
  }
  String get unread {
    return Intl.message('Unread', name: 'unread', desc: '', args: []);
  }
  String get pullToRefresh {
    return Intl.message('Pull to refresh', name: 'pullToRefresh', desc: '', args: []);
  }
  String get convertPointsHint {
    return Intl.message(
      'Collect points now! Soon you will be able to convert them into real cash in your wallet.',
      name: 'convertPointsHint',
      desc: '',
      args: [],
    );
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
