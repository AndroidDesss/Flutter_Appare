import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';

/// Full-screen gradient background matching the Android bgtwo drawable
class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.bgGradient),
      child: child,
    );
  }
}

/// White-tinted text field used on gradient screens (matches Android EditText style)
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? assetIcon;
  final IconData? icon;
  final bool obscure;
  final TextInputType inputType;
  final int maxLines;
  final VoidCallback? onTap;
  final bool readOnly;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.assetIcon,
    this.icon,
    this.obscure = false,
    this.inputType = TextInputType.text,
    this.maxLines = 1,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.editextColor, width: 1),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: inputType,
        maxLines: maxLines,
        readOnly: readOnly,
        onTap: onTap,
        cursorColor: AppColors.goldish,
        style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white70),
          prefixIcon: assetIcon != null
              ? Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(assetIcon!, width: 20, height: 20),
                )
              : (icon != null ? Icon(icon, color: Colors.white70) : null),
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }
}

/// Small dial-code (region) selector shown to the left of a phone field.
/// Styled to match [AppTextField]. Defaults to a set of common codes.
class RegionDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final List<String> codes;

  const RegionDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.codes = const ['91', '1'],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.editextColor, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          borderRadius: BorderRadius.circular(8),
          dropdownColor: AppColors.newBlue,
          iconEnabledColor: Colors.white70,
          style: const TextStyle(
              color: Colors.white, fontFamily: 'Poppins', fontSize: 15),
          items: codes
              .map((c) => DropdownMenuItem(value: c, child: Text('+$c')))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

/// Big yellow-tinted action button
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool loading;
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onTap,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        height: 48,
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.goldish, Color(0xFFE0AC12)],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          // No in-button spinner: the screen's shared LoadingOverlay is the
          // single loader. [loading] still disables the tap above.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, color: Colors.white, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Toast helper
void showToast(BuildContext context, String message,
    {ToastificationType type = ToastificationType.info}) {
  toastification.show(
    context: context,
    type: type,
    style: ToastificationStyle.flatColored,
    title: Text(message),
    autoCloseDuration: const Duration(seconds: 3),
    alignment: Alignment.bottomCenter,
  );
}

/// Full-screen loader
class LoadingOverlay extends StatelessWidget {
  final bool loading;
  final Widget child;

  const LoadingOverlay({super.key, required this.loading, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (loading)
          Container(
            color: Colors.black38,
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.goldish),
            ),
          ),
      ],
    );
  }
}

/// Back button (uses back.webp asset)
class BackIconButton extends StatelessWidget {
  const BackIconButton({super.key});
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}

/// Shared scaffold for the authentication screens.
///
/// Fills the screen with the app gradient and vertically centers its
/// [children] so the form uses the whole screen instead of clustering at the
/// top or bottom, while remaining scrollable when the keyboard is open. Set
/// [showBack] to overlay a back button in the top-left corner (it floats over
/// the centered content and does not shift it).
class AuthScaffold extends StatelessWidget {
  final bool loading;
  final bool showBack;
  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;

  const AuthScaffold({
    super.key,
    required this.loading,
    required this.children,
    this.showBack = false,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: LoadingOverlay(
          loading: loading,
          child: SafeArea(
            child: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 24),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: crossAxisAlignment,
                        children: children,
                      ),
                    ),
                  ),
                ),
                if (showBack)
                  const Positioned(top: 4, left: 4, child: BackIconButton()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
