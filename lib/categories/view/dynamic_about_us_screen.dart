import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appare/categories/view_model/catalog_view_model.dart';

class DynamicAboutUsScreen extends StatefulWidget {
  const DynamicAboutUsScreen({super.key});

  @override
  State<DynamicAboutUsScreen> createState() => _AboutUsFragmentState();
}

class _AboutUsFragmentState extends State<DynamicAboutUsScreen> {
  bool _loading = true;
  String _content = "";

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final content = await context.read<CatalogViewModel>().aboutUs();
    if (mounted) {
      setState(() {
        _content = content ??
            'Appare is a smart home inventory management app that helps you organize and track everything you own. From general items to your dress collection to fridge food expiry tracking, Appare keeps you covered.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: Colors.white));
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('About Appare',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                  )),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_content,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.6,
                        fontFamily: 'Poppins')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
