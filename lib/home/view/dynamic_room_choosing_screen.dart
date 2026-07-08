import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/inventory/view_model/inventory_view_model.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';
import 'package:appare/home/view/dynamic_home_screen.dart';

class DynamicRoomChoosingScreen extends StatefulWidget {
  const DynamicRoomChoosingScreen({super.key});

  @override
  State<DynamicRoomChoosingScreen> createState() => _RoomChoosingScreenState();
}

class _RoomChoosingScreenState extends State<DynamicRoomChoosingScreen> {
  final Set<String> _selected = {};

  static const List<String> _defaultRooms = [
    'Living Room',
    'Bedroom',
    'Kitchen',
    'Bathroom',
    'Kids Room',
    'Guest Room',
    'Dining Room',
    'Study Room',
    'Balcony',
    'Garage',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryViewModel>().loadAvailableRooms();
    });
  }

  Future<void> _submit() async {
    if (_selected.isEmpty) {
      showToast(context, 'Please select at least one room',
          type: ToastificationType.warning);
      return;
    }
    final ok = await context
        .read<InventoryViewModel>()
        .updateRoomChoices(_selected.toList());
    if (!mounted) return;
    if (ok) {
      showToast(context, 'Rooms added successfully',
          type: ToastificationType.success);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DynamicHomeScreen()),
      );
    } else {
      showToast(context, 'Please try again',
          type: ToastificationType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventoryViewModel>();
    final available = inv.availableRooms.isNotEmpty
        ? inv.availableRooms.map((r) => r.name).toList()
        : _defaultRooms;

    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: const Text('Choose Rooms'),
      ),
      body: GradientBackground(
        child: LoadingOverlay(
          loading: inv.loading,
          child: SafeArea(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Select rooms to add to your home',
                      style: TextStyle(color: Colors.white70)),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.6,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemCount: available.length,
                    itemBuilder: (_, i) {
                      final name = available[i];
                      final selected = _selected.contains(name);
                      return GestureDetector(
                        onTap: () => setState(() {
                          if (selected) {
                            _selected.remove(name);
                          } else {
                            _selected.add(name);
                          }
                        }),
                        child: Container(
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.goldish.withOpacity(0.25)
                                : Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: selected
                                    ? AppColors.goldish
                                    : Colors.white24),
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  selected
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  color: selected
                                      ? AppColors.goldish
                                      : Colors.white54,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(name,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: PrimaryButton(
                      text: 'ADD SELECTED',
                      icon: Icons.check,
                      onTap: _submit),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
