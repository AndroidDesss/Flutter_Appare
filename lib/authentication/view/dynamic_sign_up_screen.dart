import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/authentication/view_model/auth_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/authentication/view/dynamic_verification_screen.dart';

class DynamicSignUpScreen extends StatefulWidget {
  const DynamicSignUpScreen({super.key});

  @override
  State<DynamicSignUpScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<DynamicSignUpScreen> {
  final _usernameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _regionCode = '91';

  Future<void> _handleSignup() async {
    final username = _usernameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();

    if (username.isEmpty) {
      showToast(context, 'Please Enter the User Name',
          type: ToastificationType.error);
      return;
    }
    if (phone.isEmpty || phone.length > 13) {
      showToast(context, 'Invalid Phone Number',
          type: ToastificationType.error);
      return;
    }
    if (password.length < 8) {
      showToast(context, 'Minimum 8 Characters',
          type: ToastificationType.error);
      return;
    }
    if (password != confirm) {
      showToast(context, 'Passwords do not match',
          type: ToastificationType.error);
      return;
    }

    final auth = context.read<AuthViewModel>();
    final resp =
        await auth.signup(username: username, phone: phone, password: password);
    if (!mounted) return;

    final message = (resp['message'] ?? '').toString();
    if (message.contains('Already')) {
      showToast(context, message, type: ToastificationType.warning);
      return;
    }

    // Account created -> send the OTP (open_otp) before verification.
    final otpOk = await auth.sendOtp(phone, _regionCode, isSignup: true);
    if (!mounted) return;
    if (!otpOk) {
      showToast(context, 'Could not send OTP. Please try again.',
          type: ToastificationType.error);
      return;
    }

    showToast(context, 'OTP sent successfully',
        type: ToastificationType.success);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (_) => const DynamicVerificationScreen(source: 'signup')),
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
        const SizedBox(height: 12),
        const Text('Sign Up',
            style: TextStyle(
              color: AppColors.goldish,
              fontSize: 26,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
            )),
        const SizedBox(height: 20),
        AppTextField(
            controller: _usernameCtrl,
            hint: 'User Name',
            icon: Icons.person_outline),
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
                  inputType: TextInputType.phone),
            ),
          ],
        ),
        AppTextField(
            controller: _passwordCtrl,
            hint: 'Password',
            icon: Icons.lock_outline,
            obscure: true),
        AppTextField(
            controller: _confirmCtrl,
            hint: 'Confirm Password',
            icon: Icons.lock_reset,
            obscure: true),
        const SizedBox(height: 20),
        PrimaryButton(
            text: 'SIGN UP',
            icon: Icons.send,
            onTap: _handleSignup,
            loading: auth.loading),
      ],
    );
  }
}
