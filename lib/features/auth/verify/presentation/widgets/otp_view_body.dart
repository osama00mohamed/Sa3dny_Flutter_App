import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sa3dny/features/auth/presentation/views/widgets/custom_button.dart';
import 'package:sa3dny/features/auth/verify/presentation/views/create_new_password_view.dart';
import 'package:sa3dny/generated/l10n.dart';

class OtpViewBody extends StatelessWidget {
  const OtpViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: ListView(
        children: [
          const SizedBox(height: 20),
          Text(
            S.of(context).otpVerification,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            S.of(context).otpHint,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildOtpBox(context, first: true, last: false),
              _buildOtpBox(context, first: false, last: false),
              _buildOtpBox(context, first: false, last: false),
              _buildOtpBox(context, first: false, last: true),
            ],
          ),
          const SizedBox(height: 32),
          CustomButton(
            text: S.of(context).verify,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateNewPasswordView(),
                ),
              );
            },
          ),
          const SizedBox(height: 40),
          _buildResendRow(context),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildOtpBox(
    BuildContext context, {
    required bool first,
    required bool last,
  }) {
    return Container(
      height: 80,
      width: 65,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8F9),
        border: Border.all(color: const Color(0xFFE8ECF4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        autofocus: first,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) {
          if (value.length == 1 && last == false) {
            FocusScope.of(context).nextFocus();
          }
          if (value.isEmpty && first == false) {
            FocusScope.of(context).previousFocus();
          }
        },
        decoration: const InputDecoration(
          counterText: "",
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildResendRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(S.of(context).didNotReceiveCode),
        GestureDetector(
          onTap: () {},
          child: Text(
            S.of(context).resend,
            style: const TextStyle(
              color: Color(0xFF007052),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
