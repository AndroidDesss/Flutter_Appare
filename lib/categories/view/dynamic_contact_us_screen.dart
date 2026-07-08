import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/categories/view_model/catalog_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';

class DynamicContactUsScreen extends StatefulWidget {
  const DynamicContactUsScreen({super.key});

  @override
  State<DynamicContactUsScreen> createState() => _ContactUsFragmentState();
}

class _ContactUsFragmentState extends State<DynamicContactUsScreen> {
  final _messageCtrl = TextEditingController();
  bool _sending = false;

  Future<void> _submit() async {
    final msg = _messageCtrl.text.trim();
    if (msg.isEmpty) {
      showToast(context, 'Please enter your message',
          type: ToastificationType.error);
      return;
    }
    if (msg.length < 6) {
      showToast(context, 'Please enter more content',
          type: ToastificationType.error);
      return;
    }
    final catalogVm = context.read<CatalogViewModel>();
    setState(() => _sending = true);
    await catalogVm.contactUs(msg);
    setState(() => _sending = false);
    _messageCtrl.clear();
    if (!mounted) return;
    showToast(context, 'Thanks for your feedback!',
        type: ToastificationType.success);
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
        loading: _sending,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Get in Touch',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins')),
                const SizedBox(height: 8),
                const Text(
                    'We would love to hear your feedback. Drop us a message below.',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 20),
                _infoRow(Icons.email_outlined, 'support@appare.com'),
                _infoRow(Icons.phone_outlined, '+91 xxxxx xxx98'),
                _infoRow(Icons.location_on_outlined, 'Chennai, India'),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _messageCtrl,
                    maxLines: 6,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Type your message here...',
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(14),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                    text: 'SUBMIT',
                    icon: Icons.send,
                    onTap: _submit,
                    loading: _sending),
              ],
            ),
          ),
        ));
  }

  Widget _infoRow(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 18),
            const SizedBox(width: 12),
            Text(text,
                style: const TextStyle(color: Colors.white, fontSize: 14)),
          ],
        ),
      );
}
