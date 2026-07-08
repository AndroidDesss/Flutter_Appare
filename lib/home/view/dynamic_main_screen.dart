import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/build_config_utils/user_details.dart';
import 'package:appare/authentication/view_model/auth_view_model.dart';
import 'package:appare/authentication/view/dynamic_login_screen.dart';
import 'package:appare/categories/view/dynamic_categories_screen.dart';
import 'package:appare/categories/view/dynamic_whole_search_screen.dart';
import 'package:appare/categories/view/dynamic_about_us_screen.dart';
import 'package:appare/categories/view/dynamic_help_screen.dart';
import 'package:appare/categories/view/dynamic_contact_us_screen.dart';
import 'package:appare/profile/view/dynamic_profile_screen.dart';

class DynamicMainScreen extends StatefulWidget {
  const DynamicMainScreen({super.key});

  @override
  State<DynamicMainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<DynamicMainScreen> {
  int _currentTab = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> _pages = const [
    DynamicCategoriesScreen(),
    DynamicWholeSearchScreen(),
    DynamicAboutUsScreen(),
    DynamicHelpScreen(),
    DynamicContactUsScreen(),
  ];

  final List<String> _titles = const [
    'Home',
    'Search',
    'About Us',
    'Help',
    'Contact Us',
  ];

  final List<IconData> _icons = const [
    Icons.home_outlined,
    Icons.search,
    Icons.info_outline,
    Icons.help_outline,
    Icons.contact_mail_outlined,
  ];

  Future<bool> _confirmExit() async {
    final v = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.newBlue,
        title: const Text('Exit',
            style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to exit?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No', style: TextStyle(color: AppColors.goldish))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes', style: TextStyle(color: AppColors.goldish))),
        ],
      ),
    );
    return v ?? false;
  }

  void _selectDrawerItem(int i) {
    Navigator.pop(context);
    setState(() => _currentTab = i);
  }

  Future<void> _shareApp() async {
    final uri = Uri.parse('https://play.google.com/store/apps/details?id=com.homevalue.homevalue');
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _handleLogout() async {
    await context.read<AuthViewModel>().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const DynamicLoginScreen()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _confirmExit,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.newBlue,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          title: Text(_titles[_currentTab]),
          actions: [
            IconButton(
              icon: const Icon(Icons.person_outline, color: Colors.white),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DynamicProfileScreen())),
            ),
          ],
        ),
        drawer: _buildDrawer(),
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.bgGradient),
          child: _pages[_currentTab],
        ),
        bottomNavigationBar: AnimatedBottomNavigationBar.builder(
          itemCount: 5,
          tabBuilder: (int index, bool isActive) {
            final color = isActive ? AppColors.goldish : Colors.white70;
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_icons[index], size: 24, color: color),
                const SizedBox(height: 4),
                Text(_titles[index],
                    style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontFamily: 'Poppins',
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w400)),
              ],
            );
          },
          backgroundColor: AppColors.newEndBlue,
          activeIndex: _currentTab,
          gapLocation: GapLocation.none,
          notchSmoothness: NotchSmoothness.softEdge,
          onTap: (i) => setState(() => _currentTab = i),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.newBlue,
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(gradient: AppColors.bgGradient),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const DynamicProfileScreen()));
                  },
                  child: CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.goldish,
                    backgroundImage: UserDetails.userProfilePic.isNotEmpty &&
                            UserDetails.userProfilePic != 'null'
                        ? NetworkImage(UserDetails.userProfilePic)
                        : null,
                    child: (UserDetails.userProfilePic.isEmpty ||
                            UserDetails.userProfilePic == 'null')
                        ? const Icon(Icons.person, size: 34, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        UserDetails.username.isEmpty ||
                                UserDetails.username == 'null'
                            ? 'Smart Inventory'
                            : UserDetails.username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      if (UserDetails.houseName.isNotEmpty &&
                          UserDetails.houseName != 'null')
                        Text('${UserDetails.houseName} House',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _drawerItem(Icons.home_outlined, 'Home', () => _selectDrawerItem(0)),
          _drawerItem(Icons.search, 'Search', () => _selectDrawerItem(1)),
          _drawerItem(Icons.info_outline, 'About Us', () => _selectDrawerItem(2)),
          _drawerItem(Icons.help_outline, 'Help', () => _selectDrawerItem(3)),
          _drawerItem(
              Icons.contact_mail_outlined, 'Contact Us', () => _selectDrawerItem(4)),
          _drawerItem(Icons.share_outlined, 'Share App', _shareApp),
          const Divider(color: Colors.white24),
          _drawerItem(Icons.logout, 'Logout', _handleLogout),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(label,
          style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600)),
      onTap: onTap,
    );
  }
}
