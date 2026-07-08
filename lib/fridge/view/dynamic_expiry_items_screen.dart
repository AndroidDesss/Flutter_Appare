import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/fridge/entity/fridge_entity.dart';
import 'package:appare/fridge/view_model/fridge_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';

class DynamicExpiryItemsScreen extends StatefulWidget {
  const DynamicExpiryItemsScreen({super.key});

  @override
  State<DynamicExpiryItemsScreen> createState() => _ExpiryItemsScreenState();
}

class _ExpiryItemsScreenState extends State<DynamicExpiryItemsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FridgeViewModel>().loadExpiryItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final fridge = context.watch<FridgeViewModel>();
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: const Text('Expiring Soon'),
      ),
      body: GradientBackground(
        child: LoadingOverlay(
          loading: fridge.loading,
          child: SafeArea(
            child: fridge.expiryItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline,
                            color: Colors.greenAccent, size: 60),
                        const SizedBox(height: 12),
                        const Text('No items expiring soon!',
                            style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: fridge.expiryItems.length,
                    itemBuilder: (_, i) =>
                        _ExpiryTile(item: fridge.expiryItems[i]),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ExpiryTile extends StatelessWidget {
  final FridgeItemEntity item;
  const _ExpiryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent),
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
                        child: const Icon(Icons.image, color: Colors.white38)),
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
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('Expires: ${item.expireDate}',
                    style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                if (item.shop.isNotEmpty)
                  Text('Shop: ${item.shop}',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.warning_amber_rounded,
              color: AppColors.goldish, size: 24),
        ],
      ),
    );
  }
}
