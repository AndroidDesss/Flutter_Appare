import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/inventory/entity/inventory_entity.dart';
import 'package:appare/inventory/view_model/inventory_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/dress/view/dynamic_quick_add_dress_screen.dart';
import 'package:appare/inventory/view/dynamic_quick_add_screen.dart';
import 'package:appare/home/view/dynamic_box_detail_screen.dart';
import 'package:appare/home/view/dynamic_room_choosing_screen.dart';

class DynamicHomeScreen extends StatefulWidget {
  const DynamicHomeScreen({super.key});

  @override
  State<DynamicHomeScreen> createState() => _HomeActivityState();
}

class _HomeActivityState extends State<DynamicHomeScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryViewModel>().loadRooms();
    });
  }

  Future<void> _addRoom() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.newBlue,
        title: const Text('ROOM',
            style: TextStyle(color: AppColors.goldish, fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Room Here!',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            AppTextField(
                controller: ctrl,
                hint: 'Room Name',
                icon: Icons.meeting_room_outlined),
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
          await context.read<InventoryViewModel>().addRoom(ctrl.text.trim());
      if (!mounted) return;
      if (created) {
        showToast(context, 'Room created successfully',
            type: ToastificationType.success);
      } else {
        showToast(context, 'Room name already exists',
            type: ToastificationType.error);
      }
    }
  }

  void _openRoom(RoomEntity room) {
    UserDetails.roomId = room.id;
    UserDetails.roomName = room.name;
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => DynamicBoxDetailScreen(roomId: room.id, roomName: room.name)));
  }

  void _openQuickAdd() {
    if (UserDetails.categories == 'general') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const DynamicQuickAddScreen()));
    } else {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const DynamicQuickAddDressScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventoryViewModel>();
    final filtered = inv.rooms
        .where((r) => r.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    final categoryTitle = UserDetails.categories == 'general'
        ? 'General Inventory'
        : (UserDetails.categories == 'dress' ? 'Dress' : 'Rooms');

    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: Text(categoryTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.dashboard_customize_outlined,
                color: Colors.white),
            tooltip: 'Room Choosing',
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const DynamicRoomChoosingScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.add_a_photo_outlined, color: Colors.white),
            tooltip: 'Quick Add',
            onPressed: _openQuickAdd,
          ),
        ],
      ),
      body: GradientBackground(
        child: LoadingOverlay(
          loading: inv.loading,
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
                            hintText: 'Search rooms...',
                            hintStyle: TextStyle(color: Colors.white54),
                            prefixIcon:
                                Icon(Icons.search, color: Colors.white70),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? _emptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => _RoomTile(
                            room: filtered[i],
                            onTap: () => _openRoom(filtered[i]),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.goldish,
        onPressed: _addRoom,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/images/room.webp',
              width: 100, height: 100, color: Colors.white38),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 30),
            child: Text(
                'No Room Created. Please Click Add Button To Add Room',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14)),
          ),
        ],
      ),
    );
  }
}

class _RoomTile extends StatelessWidget {
  final RoomEntity room;
  final VoidCallback onTap;
  const _RoomTile({required this.room, required this.onTap});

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
              child: Image.asset('assets/images/room.webp'),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(room.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins')),
                  const SizedBox(height: 4),
                  const Text('Tap to view boxes',
                      style:
                          TextStyle(color: Colors.white54, fontSize: 12)),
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
