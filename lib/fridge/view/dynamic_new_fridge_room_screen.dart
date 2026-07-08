import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/fridge/entity/fridge_entity.dart';
import 'package:appare/fridge/view_model/fridge_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/fridge/view/dynamic_new_fridge_list_screen.dart';
import 'package:appare/fridge/view/dynamic_expiry_items_screen.dart';

class DynamicNewFridgeRoomScreen extends StatefulWidget {
  const DynamicNewFridgeRoomScreen({super.key});

  @override
  State<DynamicNewFridgeRoomScreen> createState() => _NewFridgeRoomScreenState();
}

class _NewFridgeRoomScreenState extends State<DynamicNewFridgeRoomScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FridgeViewModel>().loadFridgeRooms();
    });
  }

  void _openRoom(FridgeRoomEntity room) {
    UserDetails.roomId = room.id;
    UserDetails.roomName = room.name;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DynamicNewFridgeListScreen(roomId: room.id, roomName: room.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fridge = context.watch<FridgeViewModel>();
    final filtered = fridge.rooms
        .where((r) => r.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: const Text('Fridge / Freezer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.warning_amber_rounded,
                color: AppColors.goldish),
            tooltip: 'Expiring Items',
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const DynamicExpiryItemsScreen())),
          ),
        ],
      ),
      body: GradientBackground(
        child: LoadingOverlay(
          loading: fridge.loading,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text('${UserDetails.houseName} House',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(24)),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _query = v),
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            hintText: 'Search fridge rooms...',
                            hintStyle: TextStyle(color: Colors.white54),
                            prefixIcon:
                                Icon(Icons.search, color: Colors.white70),
                            border: InputBorder.none,
                            contentPadding:
                                EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset('assets/images/fridge.webp',
                                  width: 100,
                                  height: 100,
                                  color: Colors.white38),
                              const SizedBox(height: 16),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 30),
                                child: Text(
                                    'No fridge rooms found. Rooms will appear here after they are created in inventory.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 14)),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => GestureDetector(
                            onTap: () => _openRoom(filtered[i]),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color:
                                        AppColors.goldish.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color:
                                          AppColors.goldish.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Image.asset(
                                        'assets/images/fridge.webp'),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(filtered[i].name,
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 4),
                                        const Text('Tap to view items',
                                            style: TextStyle(
                                                color: Colors.white54,
                                                fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right,
                                      color: Colors.white54),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
