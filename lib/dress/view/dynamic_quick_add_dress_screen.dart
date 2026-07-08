import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/inventory/view_model/inventory_view_model.dart';
import 'package:appare/common_files/utilities/image_picker_util.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';

class DynamicQuickAddDressScreen extends StatefulWidget {
  const DynamicQuickAddDressScreen({super.key});

  @override
  State<DynamicQuickAddDressScreen> createState() => _QuickAddDressScreenState();
}

class _QuickAddDressScreenState extends State<DynamicQuickAddDressScreen> {
  final _room = TextEditingController();
  final _closet = TextEditingController();
  final _name = TextEditingController();
  final _count = TextEditingController();
  final _date = TextEditingController();
  final _color = TextEditingController();
  final _description = TextEditingController();
  File? _image;
  bool _uploading = false;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) _date.text = DateFormat('MM/dd/yyyy').format(picked);
  }

  Future<void> _pickImage() async {
    final f = await ImagePickerUtil.pickImage(context);
    if (f != null) setState(() => _image = f);
  }

  Future<void> _submit() async {
    if (_room.text.trim().isEmpty ||
        _closet.text.trim().isEmpty ||
        _name.text.trim().isEmpty ||
        _color.text.trim().isEmpty ||
        _count.text.trim().isEmpty ||
        _date.text.trim().isEmpty ||
        _description.text.trim().isEmpty ||
        _image == null) {
      showToast(context, 'Please fill all fields and select image',
          type: ToastificationType.error);
      return;
    }
    setState(() => _uploading = true);
    final ok = await context.read<InventoryViewModel>().quickAdd(
          name: _name.text.trim(),
          date: _date.text.trim(),
          description: _description.text.trim(),
          tag: _color.text.trim(),
          count: _count.text.trim(),
          roomName: _room.text.trim(),
          boxName: _closet.text.trim(),
          imageFile: _image!,
          keyword: 'dress',
        );
    setState(() => _uploading = false);
    if (!mounted) return;
    if (ok) {
      showToast(context, 'Dress added successfully',
          type: ToastificationType.success);
      Navigator.pop(context);
    } else {
      showToast(context, 'Failed to add', type: ToastificationType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: const Text('Quick Add Dress'),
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
                          ? ClipOval(
                              child: Image.file(_image!, fit: BoxFit.cover))
                          : const Icon(Icons.add_a_photo,
                              color: Colors.white70, size: 40),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                      controller: _room,
                      hint: 'Room Name',
                      icon: Icons.meeting_room_outlined),
                  AppTextField(
                      controller: _closet,
                      hint: 'Closet Name',
                      icon: Icons.checkroom_outlined),
                  AppTextField(
                      controller: _name,
                      hint: 'Dress Name',
                      icon: Icons.label_outline),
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
                      controller: _color,
                      hint: 'Color',
                      icon: Icons.color_lens_outlined),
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
