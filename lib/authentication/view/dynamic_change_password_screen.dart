import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/authentication/view_model/auth_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/authentication/view/dynamic_login_screen.dart';

class DynamicChangePasswordScreen extends StatefulWidget {
  const DynamicChangePasswordScreen({super.key});

  @override
  State<DynamicChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<DynamicChangePasswordScreen> {
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  Future<void> _handleSubmit() async {
    final pwd = _passwordCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();
    if (pwd.length < 8) {
      showToast(context, 'Minimum 8 Characters',
          type: ToastificationType.error);
      return;
    }
    if (pwd != confirm) {
      showToast(context, 'Passwords do not match',
          type: ToastificationType.error);
      return;
    }
    final ok = await context.read<AuthViewModel>().changePassword(pwd);
    if (!mounted) return;
    if (ok) {
      showToast(context, 'Password Updated Successfully',
          type: ToastificationType.success);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DynamicLoginScreen()),
        (r) => false,
      );
    } else {
      showToast(context, 'Please try again', type: ToastificationType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return AuthScaffold(
      loading: auth.loading,
      children: [
        const Icon(Icons.lock_reset, size: 80, color: AppColors.goldish),
        const SizedBox(height: 12),
        const Text('Reset Your Password',
            style: TextStyle(
                color: AppColors.goldish,
                fontSize: 22,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins')),
        const SizedBox(height: 30),
        AppTextField(
            controller: _passwordCtrl,
            hint: 'New Password',
            icon: Icons.lock_outline,
            obscure: true),
        AppTextField(
            controller: _confirmCtrl,
            hint: 'Confirm Password',
            icon: Icons.lock_reset,
            obscure: true),
        const SizedBox(height: 20),
        PrimaryButton(
            text: 'UPDATE',
            icon: Icons.check,
            onTap: _handleSubmit,
            loading: auth.loading),
      ],
    );
  }
}
