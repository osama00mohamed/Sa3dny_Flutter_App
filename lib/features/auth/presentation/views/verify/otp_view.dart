import 'package:flutter/material.dart';
import 'package:sa3dny/core/widgets/custom_back_button.dart';
import 'widgets/otp_view_body.dart';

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
        leading: const Padding(
          padding: EdgeInsets.only(left: 12.0, top: 8.0, bottom: 8.0),
          child: CustomBackButton(),
        ),
      ),
      body: const Padding(
        padding: EdgeInsets.only(top: 30),
        child: OtpViewBody(),
      ),
    );
  }
}
