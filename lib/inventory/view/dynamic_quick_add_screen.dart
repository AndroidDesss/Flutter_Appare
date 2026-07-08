import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/inventory/view_model/inventory_view_model.dart';
import 'package:appare/common_files/utilities/image_picker_util.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';

class DynamicQuickAddScreen extends StatefulWidget {
  const DynamicQuickAddScreen({super.key});

  @override
  State<DynamicQuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends State<DynamicQuickAddScreen> {
  final _room = TextEditingController();
  final _box = TextEditingController();
  final _name = TextEditingController();
  final _count = TextEditingController();
  final _date = TextEditingController();
  final _tag = TextEditingController();
  final _description = TextEditingController();
  File? _image;
  bool _uploading = false;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 20),
    );
    if (picked != null) _date.text = DateFormat('MM/dd/yyyy').format(picked);
  }

  Future<void> _pickImage() async {
    final f = await ImagePickerUtil.pickImage(context);
    if (f != null) setState(() => _image = f);
  }

  Future<void> _submit() async {
    if (_room.text.trim().isEmpty ||
        _box.text.trim().isEmpty ||
        _name.text.trim().isEmpty ||
        _date.text.trim().isEmpty ||
        _tag.text.trim().isEmpty ||
        _count.text.trim().isEmpty ||
        _description.text.trim().isEmpty) {
      showToast(context, 'Please fill all fields',
          type: ToastificationType.error);
      return;
    }
    if (_image == null) {
      showToast(context, 'Please select an image',
          type: ToastificationType.error);
      return;
    }
    setState(() => _uploading = true);
    final ok = await context.read<InventoryViewModel>().quickAdd(
          name: _name.text.trim(),
          date: _date.text.trim(),
          description: _description.text.trim(),
          tag: _tag.text.trim(),
          count: _count.text.trim(),
          roomName: _room.text.trim(),
          boxName: _box.text.trim(),
          imageFile: _image!,
          keyword: 'general',
        );
    setState(() => _uploading = false);
    if (!mounted) return;
    if (ok) {
      showToast(context, 'Item created successfully',
          type: ToastificationType.success);
      Navigator.pop(context);
    } else {
      showToast(context, 'Failed to create', type: ToastificationType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: const Text('Quick Add'),
      ),
      body: GradientBackground(
        child: LoadingOverlay(
          loading: _uploading,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.goldish, width: 2),
                      ),
                      child: _image != null
                          ? ClipOval(child: Image.file(_image!, fit: BoxFit.cover))
                          : const Icon(Icons.add_a_photo,
                              color: Colors.white70, size: 40),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                      controller: _room, hint: 'Room Name', icon: Icons.meeting_room_outlined),
                  AppTextField(
                      controller: _box, hint: 'Box Name', icon: Icons.inbox_outlined),
                  AppTextField(
                      controller: _name, hint: 'Item Name', icon: Icons.label_outline),
                  AppTextField(
                      controller: _count,
                      hint: 'Count',
                      icon: Icons.numbers,
                      inputType: TextInputType.number),
                  AppTextField(
                      controller: _date,
                      hint: 'Date',
                      icon: Icons.date_range,
                      readOnly: true,
                      onTap: _pickDate),
                  AppTextField(
                      controller: _tag,
                      hint: 'Tag',
                      icon: Icons.local_offer_outlined),
                  AppTextField(
                      controller: _description,
                      hint: 'Description',
                      icon: Icons.description_outlined,
                      maxLines: 3),
                  const SizedBox(height: 20),
                  PrimaryButton(
                      text: 'QUICK ADD',
                      icon: Icons.flash_on,
                      onTap: _submit,
                      loading: _uploading),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
