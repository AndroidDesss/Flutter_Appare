import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/authentication/view_model/auth_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/home/view/dynamic_main_screen.dart';

class DynamicSignUpTwoScreen extends StatefulWidget {
  const DynamicSignUpTwoScreen({super.key});

  @override
  State<DynamicSignUpTwoScreen> createState() => _Signup2ScreenState();
}

class _Signup2ScreenState extends State<DynamicSignUpTwoScreen> {
  final _houseCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();

  Future<void> _handleSubmit() async {
    if (_houseCtrl.text.trim().isEmpty ||
        _addressCtrl.text.trim().isEmpty ||
        _cityCtrl.text.trim().isEmpty ||
        _stateCtrl.text.trim().isEmpty) {
      showToast(context, 'Please fill all fields',
          type: ToastificationType.error);
      return;
    }
    final ok = await context.read<AuthViewModel>().signup2(
          houseName: _houseCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          state: _stateCtrl.text.trim(),
        );
    if (!mounted) return;
    if (!ok) {
      showToast(context, 'Could not save details. Please try again.',
          type: ToastificationType.error);
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const DynamicMainScreen()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return AuthScaffold(
      loading: auth.loading,
      children: [
        Image.asset('assets/images/appare_logo.png', width: 120, height: 120),
        const SizedBox(height: 20),
        const Text('Sign Up Details',
            style: TextStyle(
                color: AppColors.goldish,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins')),
        const SizedBox(height: 20),
        AppTextField(
            controller: _houseCtrl,
            hint: 'House Name',
            icon: Icons.home_outlined),
        AppTextField(
            controller: _addressCtrl,
            hint: 'Address',
            icon: Icons.location_on_outlined),
        AppTextField(
            controller: _cityCtrl,
            hint: 'City',
            icon: Icons.location_city_outlined),
        AppTextField(
            controller: _stateCtrl, hint: 'State', icon: Icons.map_outlined),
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
