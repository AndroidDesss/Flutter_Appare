import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/inventory/view_model/inventory_view_model.dart';
import 'package:appare/common_files/utilities/image_picker_util.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';

class DynamicAddItemDressScreen extends StatefulWidget {
  const DynamicAddItemDressScreen({super.key});

  @override
  State<DynamicAddItemDressScreen> createState() => _AddItemDressScreenState();
}

class _AddItemDressScreenState extends State<DynamicAddItemDressScreen> {
  final _name = TextEditingController();
  final _color = TextEditingController();
  final _price = TextEditingController();
  final _shop = TextEditingController();
  final _count = TextEditingController();
  final _date = TextEditingController();
  final _description = TextEditingController();
  final _tag = TextEditingController();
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
    if (_name.text.trim().isEmpty ||
        _image == null ||
        _count.text.trim().isEmpty ||
        _date.text.trim().isEmpty ||
        _description.text.trim().isEmpty ||
        _color.text.trim().isEmpty ||
        _price.text.trim().isEmpty) {
      showToast(context, 'Please fill all fields and select image',
          type: ToastificationType.error);
      return;
    }
    setState(() => _uploading = true);
    final ok = await context.read<InventoryViewModel>().addDressItem(
          name: _name.text.trim(),
          color: _color.text.trim(),
          price: _price.text.trim(),
          shop: _shop.text.trim(),
          count: _count.text.trim(),
          date: _date.text.trim(),
          description: _description.text.trim(),
          tag: _tag.text.trim(),
          imageFile: _image!,
        );
    setState(() => _uploading = false);
    if (!mounted) return;
    if (ok) {
      showToast(context, 'Dress item added',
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
        title: const Text('Add Dress'),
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
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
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
                      controller: _name,
                      hint: 'Dress Name',
                      icon: Icons.checkroom_outlined),
                  AppTextField(
                      controller: _color,
                      hint: 'Color',
                      icon: Icons.color_lens_outlined),
                  AppTextField(
                      controller: _price,
                      hint: 'Price',
                      icon: Icons.attach_money,
                      inputType: TextInputType.number),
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
                      controller: _date,
                      hint: 'Purchase Date',
                      icon: Icons.date_range,
                      readOnly: true,
                      onTap: _pickDate),
                  AppTextField(
                      controller: _description,
                      hint: 'Description',
                      icon: Icons.description_outlined,
                      maxLines: 3),
                  AppTextField(
                      controller: _tag,
                      hint: 'Tag',
                      icon: Icons.local_offer_outlined),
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
