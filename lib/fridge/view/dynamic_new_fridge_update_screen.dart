import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/fridge/view_model/fridge_view_model.dart';
import 'package:appare/common_files/utilities/image_picker_util.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';

class DynamicNewFridgeUpdateScreen extends StatefulWidget {
  final String roomId;
  final String itemId;
  const DynamicNewFridgeUpdateScreen(
      {super.key, required this.roomId, required this.itemId});

  @override
  State<DynamicNewFridgeUpdateScreen> createState() =>
      _NewFridgeUpdateScreenState();
}

class _NewFridgeUpdateScreenState extends State<DynamicNewFridgeUpdateScreen> {
  final _name = TextEditingController();
  final _shop = TextEditingController();
  final _count = TextEditingController();
  final _price = TextEditingController();
  final _purchaseDate = TextEditingController();
  final _expireDate = TextEditingController();
  final _description = TextEditingController();
  String _imageUrl = '';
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
        await context.read<FridgeViewModel>().viewFridgeItem(widget.itemId);
    if (data != null) {
      _name.text = (data['item_name'] ?? '').toString();
      _shop.text = (data['shop'] ?? '').toString();
      _count.text = (data['item_count'] ?? '').toString();
      _price.text = (data['price'] ?? '').toString();
      _purchaseDate.text =
          (data['purchase_date'] ?? data['date'] ?? '').toString();
      _expireDate.text = (data['expire_date'] ?? '').toString();
      _description.text = (data['item_description'] ?? '').toString();
      _imageUrl = (data['item_image'] ?? data['image'] ?? '').toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickPurchaseDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked != null)
      _purchaseDate.text = DateFormat('MM/dd/yyyy').format(picked);
  }

  Future<void> _pickExpireDate() async {
    final min = DateTime.now().add(const Duration(days: 2));
    final picked = await showDatePicker(
      context: context,
      initialDate: min,
      firstDate: min,
      lastDate: DateTime(DateTime.now().year + 20),
    );
    if (picked != null)
      _expireDate.text = DateFormat('MM/dd/yyyy').format(picked);
  }

  Future<void> _pickImage() async {
    final f = await ImagePickerUtil.pickImage(context);
    if (f != null) setState(() => _newImage = f);
  }

  Future<void> _update() async {
    setState(() => _loading = true);
    final ok = await context.read<FridgeViewModel>().updateFridgeItem(
          itemId: widget.itemId,
          roomId: widget.roomId,
          name: _name.text.trim(),
          shop: _shop.text.trim(),
          count: _count.text.trim(),
          price: _price.text.trim(),
          purchaseDate: _purchaseDate.text.trim(),
          expireDate: _expireDate.text.trim(),
          description: _description.text.trim(),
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
        title: const Text('Delete', style: TextStyle(color: Colors.white)),
        content: const Text('Delete this item?',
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
    if (confirm == true) {
      final ok =
          await context.read<FridgeViewModel>().deleteFridgeItem(widget.itemId);
      if (!mounted) return;
      showToast(context, ok ? 'Deleted' : 'Failed',
          type: ok ? ToastificationType.success : ToastificationType.error);
      if (ok) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: const Text('Fridge Item'),
        actions: [
          IconButton(
              icon: Icon(_editing ? Icons.check : Icons.edit,
                  color: Colors.white),
              onPressed:
                  _editing ? _update : () => setState(() => _editing = true)),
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
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.goldish, width: 2),
                      ),
                      child: ClipOval(
                        child: _newImage != null
                            ? Image.file(_newImage!, fit: BoxFit.cover)
                            : (_imageUrl.isNotEmpty &&
                                    _imageUrl.startsWith('http'))
                                ? CachedNetworkImage(
                                    imageUrl: _imageUrl, fit: BoxFit.cover)
                                : Image.asset('assets/images/noimage.webp'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _field('Item Name', _name, Icons.fastfood_outlined),
                  _field('Shop', _shop, Icons.store_outlined),
                  _field('Count', _count, Icons.numbers,
                      keyboard: TextInputType.number),
                  _field('Price', _price, Icons.attach_money,
                      keyboard: TextInputType.number),
                  _field('Purchase Date', _purchaseDate, Icons.date_range,
                      onTap: _editing ? _pickPurchaseDate : null,
                      readOnly: true),
                  _field('Expiry Date', _expireDate, Icons.event_busy_outlined,
                      onTap: _editing ? _pickExpireDate : null, readOnly: true),
                  _field(
                      'Description', _description, Icons.description_outlined,
                      maxLines: 3),
                  if (_editing) ...[
                    const SizedBox(height: 20),
                    PrimaryButton(
                        text: 'UPDATE', icon: Icons.check, onTap: _update),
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
