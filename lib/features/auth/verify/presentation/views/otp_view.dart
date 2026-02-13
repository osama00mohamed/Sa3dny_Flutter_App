import 'package:flutter/material.dart';
import 'package:sa3dny/core/widgets/custom_back_button.dart';
import 'package:sa3dny/core/widgets/language_switcher_widget.dart';
import 'package:sa3dny/features/auth/verify/presentation/widgets/otp_view_body.dart';

class OtpView extends StatelessWidget {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        // استبدال IconButton بالـ CustomBackButton الجديد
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
      body: const Padding(
        padding: EdgeInsets.only(top: 30),
        child: OtpViewBody(),
      ),
    );
  }
}
