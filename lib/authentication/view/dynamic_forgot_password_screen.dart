import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/authentication/view_model/auth_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/authentication/view/dynamic_verification_screen.dart';

class DynamicForgotPasswordScreen extends StatefulWidget {
  const DynamicForgotPasswordScreen({super.key});

  @override
  State<DynamicForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<DynamicForgotPasswordScreen> {
  final _phoneCtrl = TextEditingController();
  String _regionCode = '91';

  Future<void> _handleSubmit() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty || phone.length > 13) {
      showToast(context, 'Invalid Phone Number',
          type: ToastificationType.error);
      return;
    }
    final ok = await context
        .read<AuthViewModel>()
        .sendOtp(phone, _regionCode, isSignup: false);
    if (!mounted) return;
    if (!ok) {
      showToast(context, 'Phone number not registered',
          type: ToastificationType.error);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => const DynamicVerificationScreen(source: 'forgot')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return AuthScaffold(
      loading: auth.loading,
      showBack: true,
      children: [
        Image.asset('assets/images/appare_logo.png', width: 130, height: 130),
        const SizedBox(height: 20),
        const Text('Forgot Password',
            style: TextStyle(
                color: AppColors.goldish,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins')),
        const SizedBox(height: 10),
        const Text('Please enter your valid number & we will send an OTP',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 30),
        Row(
          children: [
            RegionDropdown(
                value: _regionCode,
                onChanged: (v) => setState(() => _regionCode = v)),
            const SizedBox(width: 10),
            Expanded(
              child: AppTextField(
                controller: _phoneCtrl,
                hint: 'Phone Number',
                icon: Icons.phone_outlined,
                inputType: TextInputType.phone,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        PrimaryButton(
            text: 'SUBMIT',
            icon: Icons.send,
            onTap: _handleSubmit,
            loading: auth.loading),
      ],
    );
  }
}
