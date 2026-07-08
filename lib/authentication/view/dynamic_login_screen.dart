import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/authentication/view_model/auth_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/home/view/dynamic_main_screen.dart';
import 'package:appare/authentication/view/dynamic_sign_up_screen.dart';
import 'package:appare/authentication/view/dynamic_sign_up_two_screen.dart';
import 'package:appare/authentication/view/dynamic_forgot_password_screen.dart';
import 'package:appare/authentication/view/dynamic_verification_screen.dart';

class DynamicLoginScreen extends StatefulWidget {
  const DynamicLoginScreen({super.key});

  @override
  State<DynamicLoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<DynamicLoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _remember = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final auth = context.read<AuthViewModel>();
    final saved = await auth.loadSavedCredentials();
    if (saved.isNotEmpty && mounted) {
      setState(() {
        _phoneCtrl.text = saved['number'] ?? '';
        _passwordCtrl.text = saved['password'] ?? '';
        _remember = true;
      });
    }
  }

  Future<void> _handleLogin() async {
    final phone = _phoneCtrl.text.trim();
    final password = _passwordCtrl.text.trim();

    if (phone.isEmpty || phone.length > 13) {
      showToast(context, 'Invalid Phone Number',
          type: ToastificationType.error);
      return;
    }
    if (password.isEmpty) {
      showToast(context, 'Invalid Password', type: ToastificationType.error);
      return;
    }
    if (password.length < 8) {
      showToast(context, 'Minimum 8 Characters',
          type: ToastificationType.error);
      return;
    }

    final auth = context.read<AuthViewModel>();
    await auth.saveCredentials(phone, password, _remember);
    final resp = await auth.login(
      phone: phone,
      password: password,
      loginType: 'normal',
    );

    if (!mounted) return;

    final logintype = resp['logintype'] ?? '';
    final housename = resp['housename'] ?? '';
    final verify = resp['verify'] ?? 'Yes';
    final message = resp['status'] ?? '';

    if (message == 'error' || auth.error.isNotEmpty) {
      showToast(
          context, auth.error.isNotEmpty ? auth.error : 'Invalid credentials',
          type: ToastificationType.error);
      return;
    }

    if (logintype != 'normal' && logintype.isNotEmpty) {
      showToast(context, 'Already Have an Account in $logintype',
          type: ToastificationType.warning);
      return;
    }

    if (verify == 'No') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const DynamicVerificationScreen(source: 'signup'),
        ),
      );
      return;
    }

    if (housename == 'null' || housename.isEmpty) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DynamicSignUpTwoScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DynamicMainScreen()),
      );
    }
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      final googleSignIn = GoogleSignIn(scopes: ['email']);
      final account = await googleSignIn.signIn();
      if (account == null) return;

      final auth = context.read<AuthViewModel>();
      final resp = await auth.login(
        email: account.email,
        username: account.displayName ?? '',
        profilePic: account.photoUrl ?? '',
        loginType: 'gmail',
      );

      if (!mounted) return;

      final logintype = resp['logintype'] ?? '';
      final housename = resp['housename'] ?? '';

      if (logintype != 'gmail' && logintype.isNotEmpty) {
        showToast(context, 'Already Have an Account in $logintype',
            type: ToastificationType.warning);
        return;
      }

      if (housename == 'null' || housename.isEmpty) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DynamicSignUpTwoScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DynamicMainScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        showToast(context, 'Google sign-in failed',
            type: ToastificationType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return AuthScaffold(
      loading: auth.loading,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Image.asset(
            'assets/images/appare_logo.png',
            width: 160,
            height: 150,
          ),
        ),
        const SizedBox(height: 20),
        AppTextField(
          controller: _phoneCtrl,
          hint: 'Phone Number',
          icon: Icons.phone_outlined,
          inputType: TextInputType.phone,
        ),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.editextColor, width: 1),
          ),
          child: TextField(
            controller: _passwordCtrl,
            obscureText: _obscure,
            style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
            decoration: InputDecoration(
              hintText: 'Password',
              hintStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off,
                    color: Colors.white70),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            ),
          ),
        ),
        Row(
          children: [
            Checkbox(
              value: _remember,
              onChanged: (v) => setState(() => _remember = v ?? false),
              checkColor: AppColors.newBlue,
              activeColor: AppColors.goldish,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
            ),
            const SizedBox(width: 6),
            const Text('Remember Me',
                style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600)),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const DynamicForgotPasswordScreen()),
              ),
              child: const Text('Forgot Password',
                  style: TextStyle(
                      color: AppColors.goldish,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        PrimaryButton(
          text: 'LOGIN',
          icon: Icons.send,
          onTap: _handleLogin,
          loading: auth.loading,
        ),
        const SizedBox(height: 10),
        Center(
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DynamicSignUpScreen()),
            ),
            child: const Text(
              "You don't have an account?  Sign Up",
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        GestureDetector(
          onTap: _handleGoogleSignIn,
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.red,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/gmailmsg.webp',
                    width: 25, height: 25),
                const SizedBox(width: 12),
                const Text('Connect with Gmail',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
