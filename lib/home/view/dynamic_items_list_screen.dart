import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/inventory/entity/inventory_entity.dart';
import 'package:appare/inventory/view_model/inventory_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/dress/view/dynamic_add_item_dress_screen.dart';
import 'package:appare/dress/view/dynamic_item_detail_dress_screen.dart';
import 'package:appare/inventory/view/dynamic_add_item_screen.dart';
import 'package:appare/inventory/view/dynamic_item_detail_screen.dart';

class DynamicItemsListScreen extends StatefulWidget {
  final String boxId;
  final String boxName;
  const DynamicItemsListScreen(
      {super.key, required this.boxId, required this.boxName});

  @override
  State<DynamicItemsListScreen> createState() => _ItemsListScreenState();
}

class _ItemsListScreenState extends State<DynamicItemsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryViewModel>().loadItems(widget.boxId);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  Future<void> _addItem() async {
    if (UserDetails.categories == 'general') {
      await Navigator.push(context,
          MaterialPageRoute(builder: (_) => const DynamicAddItemScreen()));
    } else {
      await Navigator.push(context,
          MaterialPageRoute(builder: (_) => const DynamicAddItemDressScreen()));
    }
    if (mounted) {
      context.read<InventoryViewModel>().loadItems(widget.boxId);
    }
  }

  void _openItem(ItemEntity item) async {
    UserDetails.itemId = item.id;
    if (UserDetails.categories == 'general') {
      await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => DynamicItemDetailScreen(itemId: item.id)));
    } else {
      await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => DynamicItemDetailDressScreen(itemId: item.id)));
    }
    if (mounted) {
      context.read<InventoryViewModel>().loadItems(widget.boxId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventoryViewModel>();
    final label = UserDetails.categories == 'general' ? 'Box' : 'Closet';
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: Text('${widget.boxName} $label'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: _addItem,
          ),
        ],
      ),
      body: GradientBackground(
        child: LoadingOverlay(
          loading: inv.loading,
          child: SafeArea(
            child: inv.items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/images/item.webp',
                            width: 100, height: 100, color: Colors.white38),
                        const SizedBox(height: 16),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30),
                          child: Text(
                              'No Item Created. Please Click Add Button To Add Item',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: inv.items.length,
                    itemBuilder: (_, i) => _ItemTile(
                      item: inv.items[i],
                      onTap: () => _openItem(inv.items[i]),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final ItemEntity item;
  final VoidCallback onTap;
  const _ItemTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.goldish.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: (item.image.isNotEmpty && item.image.startsWith('http'))
                    ? CachedNetworkImage(
                        imageUrl: item.image,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                            color: Colors.white12,
                            child: const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.white))),
                        errorWidget: (_, __, ___) => Container(
                            color: Colors.white12,
                            child: const Icon(Icons.image,
                                color: Colors.white38, size: 40)),
                      )
                    : Container(
                        color: Colors.white12,
                        child: Image.asset('assets/images/noimage.webp')),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              child: Text(item.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins')),
            ),
          ],
        ),
      ),
    );
  }
}
