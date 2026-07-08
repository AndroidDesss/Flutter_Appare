import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/authentication/view_model/auth_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/authentication/view/dynamic_sign_up_two_screen.dart';
import 'package:appare/authentication/view/dynamic_change_password_screen.dart';

class DynamicVerificationScreen extends StatefulWidget {
  /// 'signup' â†’ goes to Signup2 after verify; 'forgot' â†’ goes to ChangePassword
  final String source;
  const DynamicVerificationScreen({super.key, required this.source});

  @override
  State<DynamicVerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<DynamicVerificationScreen> {
  final _otpCtrl = TextEditingController();

  Future<void> _handleVerify() async {
    final otp = _otpCtrl.text.trim();
    if (otp.isEmpty) {
      showToast(context, 'Please Enter OTP Number',
          type: ToastificationType.error);
      return;
    }
    final ok = await context.read<AuthViewModel>().verify(otp);
    if (!mounted) return;
    if (!ok) {
      showToast(context, 'Invalid OTP', type: ToastificationType.error);
      return;
    }
    if (widget.source == 'signup') {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const DynamicSignUpTwoScreen()));
    } else {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => const DynamicChangePasswordScreen()));
    }
  }

  Future<void> _handleResend() async {
    final ok = await context
        .read<AuthViewModel>()
        .resendOtp(isSignup: widget.source == 'signup');
    if (!mounted) return;
    showToast(
      context,
      ok ? 'OTP resent successfully' : 'Could not resend OTP. Please try again.',
      type: ok ? ToastificationType.success : ToastificationType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return AuthScaffold(
      loading: auth.loading,
      showBack: true,
      children: [
        const Icon(Icons.verified_user_outlined,
            size: 80, color: AppColors.goldish),
        const SizedBox(height: 20),
        const Text('Verification',
            style: TextStyle(
                color: AppColors.goldish,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins')),
        const SizedBox(height: 8),
        const Text('Please wait while we verify your number',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 40),
        AppTextField(
          controller: _otpCtrl,
          hint: 'OTP',
          icon: Icons.password,
          inputType: TextInputType.number,
        ),
        const SizedBox(height: 20),
        PrimaryButton(
            text: 'VERIFY',
            icon: Icons.check,
            onTap: _handleVerify,
            loading: auth.loading),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Didn't get the code? ",
                style: TextStyle(color: Colors.white70)),
            GestureDetector(
              onTap: _handleResend,
              child: const Text('Resend',
                  style: TextStyle(
                      color: Colors.white,
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ],
    );
  }
}
