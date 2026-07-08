import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/fridge/entity/fridge_entity.dart';
import 'package:appare/fridge/view_model/fridge_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/fridge/view/dynamic_new_fridge_add_screen.dart';
import 'package:appare/fridge/view/dynamic_new_fridge_update_screen.dart';

class DynamicNewFridgeListScreen extends StatefulWidget {
  final String roomId;
  final String roomName;
  const DynamicNewFridgeListScreen(
      {super.key, required this.roomId, required this.roomName});

  @override
  State<DynamicNewFridgeListScreen> createState() => _NewFridgeListScreenState();
}

class _NewFridgeListScreenState extends State<DynamicNewFridgeListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FridgeViewModel>().loadFridgeItems(widget.roomId);
    });
  }

  Future<void> _addItem() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => DynamicNewFridgeAddScreen(roomId: widget.roomId)),
    );
    if (mounted) {
      context.read<FridgeViewModel>().loadFridgeItems(widget.roomId);
    }
  }

  Future<void> _openItem(FridgeItemEntity item) async {
    UserDetails.itemId = item.itemId;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DynamicNewFridgeUpdateScreen(roomId: widget.roomId, itemId: item.itemId),
      ),
    );
    if (mounted) {
      context.read<FridgeViewModel>().loadFridgeItems(widget.roomId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fridge = context.watch<FridgeViewModel>();
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: Text('${widget.roomName}'),
        actions: [
          IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: _addItem),
        ],
      ),
      body: GradientBackground(
        child: LoadingOverlay(
          loading: fridge.loading,
          child: SafeArea(
            child: fridge.items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/images/fridge.webp',
                            width: 100, height: 100, color: Colors.white38),
                        const SizedBox(height: 16),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30),
                          child: Text(
                              'No fridge items yet. Tap + to add your first item.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: fridge.items.length,
                    itemBuilder: (_, i) => _FridgeTile(
                      item: fridge.items[i],
                      onTap: () => _openItem(fridge.items[i]),
                    ),
                  ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.goldish,
        onPressed: _addItem,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _FridgeTile extends StatelessWidget {
  final FridgeItemEntity item;
  final VoidCallback onTap;
  const _FridgeTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Try to compute days until expiry
    Widget expiryBadge = const SizedBox.shrink();
    if (item.expireDate.isNotEmpty) {
      try {
        final parts = item.expireDate.split(RegExp(r'[/-]'));
        if (parts.length == 3) {
          // handle MM/dd/yy or yyyy-MM-dd
          DateTime? d;
          if (parts[0].length == 4) {
            d = DateTime(
                int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
          } else {
            int y = int.parse(parts[2]);
            if (y < 100) y += 2000;
            d = DateTime(y, int.parse(parts[0]), int.parse(parts[1]));
          }
          final days = d.difference(DateTime.now()).inDays;
          final color = days < 0
              ? Colors.red
              : (days <= 2 ? Colors.orangeAccent : Colors.greenAccent);
          expiryBadge = Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color),
            ),
            child: Text(
                days < 0 ? 'Expired' : (days == 0 ? 'Today' : '${days}d left'),
                style: TextStyle(
                    color: color, fontSize: 11, fontWeight: FontWeight.w600)),
          );
        }
      } catch (_) {}
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.goldish.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: (item.image.isNotEmpty && item.image.startsWith('http'))
                  ? CachedNetworkImage(
                      imageUrl: item.image,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                          width: 60,
                          height: 60,
                          color: Colors.white12,
                          child:
                              const Icon(Icons.image, color: Colors.white38)),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      color: Colors.white12,
                      child: const Icon(Icons.image, color: Colors.white38)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                  const SizedBox(height: 4),
                  if (item.shop.isNotEmpty)
                    Text('Shop: ${item.shop}',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12)),
                  if (item.expireDate.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: expiryBadge,
                    ),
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
