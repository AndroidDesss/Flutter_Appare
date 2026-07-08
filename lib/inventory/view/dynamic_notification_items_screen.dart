import 'package:flutter/material.dart';
import 'package:appare/common_files/widgets/common_widgets.dart';

class DynamicNotificationItemsScreen extends StatelessWidget {
  const DynamicNotificationItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackIconButton(),
        title: const Text('Notifications'),
      ),
      body: const GradientBackground(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_none,
                    color: Colors.white38, size: 80),
                SizedBox(height: 20),
                Text('No new notifications',
                    style: TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
