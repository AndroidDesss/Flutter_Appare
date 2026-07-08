import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/home/view/dynamic_home_screen.dart';
import 'package:appare/fridge/view/dynamic_new_fridge_room_screen.dart';

class DynamicCategoriesScreen extends StatelessWidget {
  const DynamicCategoriesScreen({super.key});

  static const List<Map<String, String>> _categories = [
    {'name': 'General Inventory', 'icon': 'assets/images/activegeneral.webp'},
    {'name': 'Dress', 'icon': 'assets/images/activedress.webp'},
    {'name': 'Fridge/Freezer', 'icon': 'assets/images/activefridge.webp'},
    {'name': 'Furniture', 'icon': 'assets/images/activefurniture.webp'},
    {'name': 'Vehicle', 'icon': 'assets/images/vehicle.webp'},
    {'name': 'Storage', 'icon': 'assets/images/activestorage.webp'},
  ];

  void _handleTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        UserDetails.categories = 'general';
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const DynamicHomeScreen()));
        break;
      case 1:
        UserDetails.categories = 'dress';
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const DynamicHomeScreen()));
        break;
      case 2:
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const DynamicNewFridgeRoomScreen()));
        break;
      case 3:
      case 4:
      case 5:
        _showComingSoon(context, _categories[index]['name']!);
        break;
    }
  }

  void _showComingSoon(BuildContext context, String category) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.newBlue,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.goldish.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.info_outline,
                  color: AppColors.goldish, size: 32),
            ),
            const SizedBox(height: 20),
            Text('$category - Coming Soon!',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 10),
            const Text(
                'This feature will be available in the next update. Stay tuned!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.goldish,
                    padding: const EdgeInsets.symmetric(vertical: 12)),
                child: const Text('OK',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi, ${UserDetails.username.isEmpty || UserDetails.username == "null" ? "there" : UserDetails.username}!',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins'),
                  ),
                  const SizedBox(height: 4),
                  const Text('Manage your home inventory',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: MasonryGridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                itemCount: _categories.length,
                itemBuilder: (context, i) => _CategoryTile(
                  name: _categories[i]['name']!,
                  iconPath: _categories[i]['icon']!,
                  onTap: () => _handleTap(context, i),
                  height: i.isEven ? 170 : 140,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String name;
  final String iconPath;
  final VoidCallback onTap;
  final double height;

  const _CategoryTile({
    required this.name,
    required this.iconPath,
    required this.onTap,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.newStartBlue.withOpacity(0.9),
              AppColors.newEndBlue.withOpacity(0.9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.goldish.withOpacity(0.4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(iconPath, width: 56, height: 56),
              const SizedBox(height: 10),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
