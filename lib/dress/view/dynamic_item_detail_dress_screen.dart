import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:intl/intl.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/inventory/view_model/inventory_view_model.dart';
import 'package:appare/common_files/utilities/image_picker_util.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';

class DynamicItemDetailDressScreen extends StatefulWidget {
  final String itemId;
  const DynamicItemDetailDressScreen({super.key, required this.itemId});

  @override
  State<DynamicItemDetailDressScreen> createState() => _ItemDetailDressScreenState();
}

class _ItemDetailDressScreenState extends State<DynamicItemDetailDressScreen> {
  final _name = TextEditingController();
  final _color = TextEditingController();
  final _price = TextEditingController();
  final _shop = TextEditingController();
  final _count = TextEditingController();
  final _date = TextEditingController();
  final _description = TextEditingController();
  final _tag = TextEditingController();
  String _imageUrl = "";
  File? _newImage;
  bool _loading = true;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data =
        await context.read<InventoryViewModel>().viewDressItem(widget.itemId);
    if (data != null) {
      _name.text = (data['item_name'] ?? '').toString();
      _color.text = (data['color'] ?? '').toString();
      _price.text = (data['price'] ?? data['item_price'] ?? '').toString();
      _shop.text = (data['shop'] ?? '').toString();
      _count.text = (data['item_count'] ?? '').toString();
      _date.text = (data['purchase_date'] ?? data['date'] ?? '').toString();
      _description.text = (data['item_description'] ?? '').toString();
      _tag.text = (data['tag'] ?? '').toString();
      _imageUrl = (data['item_image'] ?? data['image'] ?? '').toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 20),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
              primary: AppColors.goldish, surface: AppColors.newBlue),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _date.text = DateFormat('MM/dd/yyyy').format(picked));
    }
  }

  Future<void> _pickImage() async {
    final f = await ImagePickerUtil.pickImage(context);
    if (f != null) setState(() => _newImage = f);
  }

  Future<void> _update() async {
    final inventoryVm = context.read<InventoryViewModel>();
    setState(() => _loading = true);
    final ok = await inventoryVm.updateDressItem(
      itemId: widget.itemId,
      name: _name.text.trim(),
      color: _color.text.trim(),
      price: _price.text.trim(),
      shop: _shop.text.trim(),
      count: _count.text.trim(),
      date: _date.text.trim(),
      description: _description.text.trim(),
      tag: _tag.text.trim(),
      imageFile: _newImage,
    );
    setState(() {
      _loading = false;
      _editing = false;
    });
    if (!mounted) return;
    showToast(context, ok ? 'Updated' : 'Failed',
        type: ok ? ToastificationType.success : ToastificationType.error);
    if (ok) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.newBlue,
        title: const Text('Delete Dress', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No', style: TextStyle(color: Colors.white54))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes',
                  style: TextStyle(color: AppColors.goldish))),
        ],
      ),
    );
    if (confirm != true) return;
    final ok = await context.read<InventoryViewModel>().deleteItem();
    if (!mounted) return;
    showToast(context, ok ? 'Deleted' : 'Failed',
        type: ok ? ToastificationType.success : ToastificationType.error);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: const Text('Dress Details'),
        actions: [
          IconButton(
              icon: Icon(_editing ? Icons.check : Icons.edit, color: Colors.white),
              onPressed: _editing ? _update : () => setState(() => _editing = true)),
          IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: _delete),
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
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.goldish, width: 2),
                      ),
                      child: ClipOval(
                        child: _newImage != null
                            ? Image.file(_newImage!, fit: BoxFit.cover)
                            : (_imageUrl.isNotEmpty && _imageUrl.startsWith('http'))
                                ? CachedNetworkImage(
                                    imageUrl: _imageUrl, fit: BoxFit.cover)
                                : Image.asset('assets/images/noimage.webp'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _field('Dress Name', _name, Icons.checkroom_outlined),
                  _field('Color', _color, Icons.color_lens_outlined),
                  _field('Price', _price, Icons.attach_money,
                      keyboard: TextInputType.number),
                  _field('Shop', _shop, Icons.store_outlined),
                  _field('Count', _count, Icons.numbers,
                      keyboard: TextInputType.number),
                  _field('Date', _date, Icons.date_range,
                      onTap: _editing ? _pickDate : null, readOnly: true),
                  _field('Description', _description, Icons.description_outlined,
                      maxLines: 3),
                  _field('Tag', _tag, Icons.local_offer_outlined),
                  if (_editing) ...[
                    const SizedBox(height: 20),
                    PrimaryButton(text: 'UPDATE', icon: Icons.check, onTap: _update),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(String hint, TextEditingController ctrl, IconData icon,
      {TextInputType keyboard = TextInputType.text,
      int maxLines = 1,
      VoidCallback? onTap,
      bool readOnly = false}) {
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
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboard,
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
}
