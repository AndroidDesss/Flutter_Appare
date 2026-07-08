import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/fridge/view_model/fridge_view_model.dart';
import 'package:appare/common_files/utilities/image_picker_util.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';

class DynamicNewFridgeAddScreen extends StatefulWidget {
  final String roomId;
  const DynamicNewFridgeAddScreen({super.key, required this.roomId});

  @override
  State<DynamicNewFridgeAddScreen> createState() => _NewFridgeAddScreenState();
}

class _NewFridgeAddScreenState extends State<DynamicNewFridgeAddScreen> {
  final _name = TextEditingController();
  final _shop = TextEditingController();
  final _count = TextEditingController();
  final _price = TextEditingController();
  final _purchaseDate = TextEditingController();
  final _expireDate = TextEditingController();
  final _description = TextEditingController();
  File? _image;
  bool _uploading = false;

  Future<void> _pickPurchaseDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked != null) {
      _purchaseDate.text = DateFormat('MM/dd/yyyy').format(picked);
    }
  }

  Future<void> _pickExpireDate() async {
    final min = DateTime.now().add(const Duration(days: 2));
    final picked = await showDatePicker(
      context: context,
      initialDate: min,
      firstDate: min,
      lastDate: DateTime(DateTime.now().year + 20),
    );
    if (picked != null) {
      _expireDate.text = DateFormat('MM/dd/yyyy').format(picked);
    }
  }

  Future<void> _pickImage() async {
    final f = await ImagePickerUtil.pickImage(context);
    if (f != null) setState(() => _image = f);
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty ||
        _shop.text.trim().isEmpty ||
        _count.text.trim().isEmpty ||
        _price.text.trim().isEmpty ||
        _purchaseDate.text.trim().isEmpty ||
        _expireDate.text.trim().isEmpty ||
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
    final ok = await context.read<FridgeViewModel>().addFridgeItem(
          roomId: widget.roomId,
          name: _name.text.trim(),
          shop: _shop.text.trim(),
          count: _count.text.trim(),
          price: _price.text.trim(),
          purchaseDate: _purchaseDate.text.trim(),
          expireDate: _expireDate.text.trim(),
          description: _description.text.trim(),
          imageFile: _image!,
        );
    setState(() => _uploading = false);
    if (!mounted) return;
    if (ok) {
      showToast(context, 'Fridge item added',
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
        title: const Text('Add Fridge Item'),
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
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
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
                      icon: Icons.fastfood_outlined),
                  AppTextField(
                      controller: _shop,
                      hint: 'Shop',
                      icon: Icons.store_outlined),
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
                      controller: _purchaseDate,
                      hint: 'Purchase Date',
                      icon: Icons.date_range,
                      readOnly: true,
                      onTap: _pickPurchaseDate),
                  AppTextField(
                      controller: _expireDate,
                      hint: 'Expiry Date',
                      icon: Icons.event_busy_outlined,
                      readOnly: true,
                      onTap: _pickExpireDate),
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
