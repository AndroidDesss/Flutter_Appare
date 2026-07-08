import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/authentication/view_model/auth_view_model.dart';
import 'package:appare/profile/view_model/profile_view_model.dart';
import 'package:appare/common_files/utilities/image_picker_util.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/authentication/view/dynamic_change_password_screen.dart';
import 'package:appare/authentication/view/dynamic_login_screen.dart';

class DynamicProfileScreen extends StatefulWidget {
  const DynamicProfileScreen({super.key});

  @override
  State<DynamicProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<DynamicProfileScreen> {
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _country = TextEditingController();
  String _profilePic = '';
  File? _newProfile;
  bool _loading = true;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await context.read<ProfileViewModel>().viewProfile();
    if (data != null) {
      _username.text =
          (data['signup_user_username'] ?? UserDetails.username).toString();
      _email.text =
          (data['signup_user_email_id'] ?? UserDetails.mailId).toString();
      _address.text = (data['address'] ?? '').toString();
      _phone.text = (data['phone_number'] ?? '').toString();
      _country.text = (data['country'] ?? '').toString();
      _profilePic =
          (data['profile_picture'] ?? UserDetails.userProfilePic).toString();
    } else {
      _username.text = UserDetails.username;
      _email.text = UserDetails.mailId;
      _profilePic = UserDetails.userProfilePic;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickImage() async {
    final f = await ImagePickerUtil.pickImage(context);
    if (f != null) setState(() => _newProfile = f);
  }

  Future<void> _save() async {
    final profileVm = context.read<ProfileViewModel>();
    setState(() => _loading = true);
    final ok = await profileVm.updateProfile(
      username: _username.text.trim(),
      address: _address.text.trim(),
      email: _email.text.trim(),
      country: _country.text.trim(),
      imageFile: _newProfile,
    );
    setState(() {
      _loading = false;
      _editing = false;
    });
    if (!mounted) return;
    if (ok) {
      UserDetails.username = _username.text.trim();
      UserDetails.mailId = _email.text.trim();
      showToast(context, 'Profile updated', type: ToastificationType.success);
    } else {
      showToast(context, 'Update failed', type: ToastificationType.error);
    }
  }

  Future<void> _logout() async {
    await context.read<AuthViewModel>().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const DynamicLoginScreen()),
      (r) => false,
    );
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.newBlue,
        title:
            const Text('Delete Account', style: TextStyle(color: Colors.white)),
        content: const Text(
            'This will permanently delete your account and all data. Continue?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.white54))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirm != true) return;
    final ok = await context.read<AuthViewModel>().deleteAccount();
    if (!mounted) return;
    if (ok) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DynamicLoginScreen()),
        (r) => false,
      );
    } else {
      showToast(context, 'Delete failed', type: ToastificationType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: const Text('My Profile'),
        actions: [
          IconButton(
              icon: Icon(_editing ? Icons.check : Icons.edit,
                  color: Colors.white),
              onPressed:
                  _editing ? _save : () => setState(() => _editing = true)),
        ],
      ),
      body: GradientBackground(
        child: LoadingOverlay(
          loading: _loading,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _editing ? _pickImage : null,
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.goldish.withOpacity(0.2),
                        border: Border.all(color: AppColors.goldish, width: 3),
                      ),
                      child: ClipOval(
                        child: _newProfile != null
                            ? Image.file(_newProfile!, fit: BoxFit.cover)
                            : (_profilePic.isNotEmpty &&
                                    _profilePic.startsWith('http'))
                                ? CachedNetworkImage(
                                    imageUrl: _profilePic, fit: BoxFit.cover)
                                : const Icon(Icons.person,
                                    color: Colors.white, size: 70),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _field('Username', _username, Icons.person_outline),
                  _field('Email', _email, Icons.email_outlined),
                  _field('Phone', _phone, Icons.phone_outlined),
                  _field('Address', _address, Icons.location_on_outlined,
                      maxLines: 2),
                  _field('Country', _country, Icons.public_outlined),
                  const SizedBox(height: 20),
                  if (_editing)
                    PrimaryButton(
                        text: 'SAVE', icon: Icons.check, onTap: _save),
                  const SizedBox(height: 10),
                  _actionTile(
                      Icons.lock_reset,
                      'Change Password',
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const DynamicChangePasswordScreen()))),
                  _actionTile(Icons.logout, 'Logout', _logout),
                  _actionTile(
                      Icons.delete_outline, 'Delete Account', _deleteAccount,
                      color: Colors.redAccent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(String hint, TextEditingController ctrl, IconData icon,
      {int maxLines = 1}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.editextColor),
      ),
      child: TextField(
        controller: ctrl,
        enabled: _editing,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54),
          prefixIcon: Icon(icon, color: Colors.white70),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  Widget _actionTile(IconData icon, String label, VoidCallback onTap,
      {Color color = Colors.white}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label,
            style: TextStyle(
                color: color,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        onTap: onTap,
      ),
    );
  }
}
