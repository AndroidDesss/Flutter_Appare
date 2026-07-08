import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/inventory/entity/inventory_entity.dart';
import 'package:appare/inventory/view_model/inventory_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/home/view/dynamic_items_list_screen.dart';

class DynamicBoxDetailScreen extends StatefulWidget {
  final String roomId;
  final String roomName;

  const DynamicBoxDetailScreen({
    super.key,
    required this.roomId,
    required this.roomName,
  });

  @override
  State<DynamicBoxDetailScreen> createState() => _BoxDetailScreenState();
}

class _BoxDetailScreenState extends State<DynamicBoxDetailScreen> {
  String get _label =>
      UserDetails.categories == 'general' ? 'Box' : 'Closet';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryViewModel>().loadBoxes(widget.roomId);
    });
  }

  Future<void> _addBox() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.newBlue,
        title: Text(_label.toUpperCase(),
            style: const TextStyle(
                color: AppColors.goldish, fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add $_label Here!',
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            AppTextField(
                controller: ctrl,
                hint: '$_label Name',
                icon: Icons.inbox_outlined),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.white54))),
          TextButton(
              onPressed: () {
                if (ctrl.text.trim().isEmpty) {
                  showToast(context, 'Please Enter the Name',
                      type: ToastificationType.error);
                  return;
                }
                Navigator.pop(context, true);
              },
              child: const Text('Done',
                  style: TextStyle(
                      color: AppColors.goldish, fontWeight: FontWeight.w600))),
        ],
      ),
    );
    if (ok == true) {
      final created =
          await context.read<InventoryViewModel>().addBox(ctrl.text.trim());
      if (!mounted) return;
      if (created) {
        showToast(context, '$_label created successfully',
            type: ToastificationType.success);
      } else {
        showToast(context, 'Name already exists',
            type: ToastificationType.error);
      }
    }
  }

  void _openBox(BoxEntity box) {
    UserDetails.boxId = box.id;
    UserDetails.boxName = box.name;
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => DynamicItemsListScreen(boxId: box.id, boxName: box.name)));
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventoryViewModel>();
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: Text('${widget.roomName} Room'),
      ),
      body: GradientBackground(
        child: LoadingOverlay(
          loading: inv.loading,
          child: SafeArea(
            child: inv.boxes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/images/box.webp',
                            width: 100, height: 100, color: Colors.white38),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Text(
                              'No $_label Created. Please Click Add Button To Add $_label',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: inv.boxes.length,
                    itemBuilder: (_, i) => _BoxTile(
                      box: inv.boxes[i],
                      label: _label,
                      onTap: () => _openBox(inv.boxes[i]),
                    ),
                  ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.goldish,
        onPressed: _addBox,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _BoxTile extends StatelessWidget {
  final BoxEntity box;
  final String label;
  final VoidCallback onTap;
  const _BoxTile(
      {required this.box, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.goldish.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.goldish.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset('assets/images/box.webp'),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(box.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('$label',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}
