import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/inventory/view_model/inventory_view_model.dart';
import 'package:appare/common_files/utilities/image_picker_util.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';

class DynamicAddItemScreen extends StatefulWidget {
  const DynamicAddItemScreen({super.key});

  @override
  State<DynamicAddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<DynamicAddItemScreen> {
  final _name = TextEditingController();
  final _date = TextEditingController();
  final _description = TextEditingController();
  final _tag = TextEditingController();
  final _count = TextEditingController();
  final _price = TextEditingController();
  File? _image;
  bool _uploading = false;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 20),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:
              const ColorScheme.dark(primary: AppColors.goldish, surface: AppColors.newBlue),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      _date.text = DateFormat('MM/dd/yyyy').format(picked);
    }
  }

  Future<void> _pickImage() async {
    final file = await ImagePickerUtil.pickImage(context);
    if (file != null) setState(() => _image = file);
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) {
      return showToast(context, 'Please Enter The Item Name',
          type: ToastificationType.error);
    }
    if (_image == null) {
      return showToast(context, 'Please Select Image For Item',
          type: ToastificationType.error);
    }
    if (_count.text.trim().isEmpty) {
      return showToast(context, 'Please Enter The Item Count',
          type: ToastificationType.error);
    }
    if (_date.text.trim().isEmpty) {
      return showToast(context, 'Please Enter The Date',
          type: ToastificationType.error);
    }
    if (_description.text.trim().isEmpty) {
      return showToast(context, 'Please Enter The Item Description',
          type: ToastificationType.error);
    }
    if (_tag.text.trim().isEmpty) {
      return showToast(context, 'Please Enter The Tag Name',
          type: ToastificationType.error);
    }
    if (_price.text.trim().isEmpty) {
      return showToast(context, 'Please Enter The Item Price',
          type: ToastificationType.error);
    }

    setState(() => _uploading = true);
    final ok = await context.read<InventoryViewModel>().addItem(
          name: _name.text.trim(),
          date: _date.text.trim(),
          description: _description.text.trim(),
          tag: _tag.text.trim(),
          count: _count.text.trim(),
          price: _price.text.trim(),
          imageFile: _image!,
        );
    setState(() => _uploading = false);
    if (!mounted) return;
    if (ok) {
      showToast(context, 'Successfully Item Created',
          type: ToastificationType.success);
      Navigator.pop(context);
    } else {
      showToast(context, 'Item name or tag already exists',
          type: ToastificationType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: const Text('Add Item'),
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
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(75),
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
                      controller: _name,
                      hint: 'Item Name',
                      icon: Icons.label_outline),
                  AppTextField(
                      controller: _count,
                      hint: 'Count',
                      icon: Icons.numbers,
                      inputType: TextInputType.number),
                  AppTextField(
                      controller: _price,
                      hint: 'Price',
                      icon: Icons.attach_money,
                      inputType: TextInputType.number),
                  AppTextField(
                      controller: _date,
                      hint: 'Purchase Date',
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
                      text: 'UPLOAD',
                      icon: Icons.cloud_upload_outlined,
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
