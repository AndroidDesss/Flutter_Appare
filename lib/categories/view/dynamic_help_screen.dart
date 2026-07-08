import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appare/categories/entity/catalog_entity.dart';
import 'package:appare/categories/view_model/catalog_view_model.dart';

class DynamicHelpScreen extends StatefulWidget {
  const DynamicHelpScreen({super.key});

  @override
  State<DynamicHelpScreen> createState() => _HelpFragmentState();
}

class _HelpFragmentState extends State<DynamicHelpScreen> {
  bool _loading = true;
  List<HelpEntity> _list = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await context.read<CatalogViewModel>().helpList();
    if (mounted) {
      setState(() {
        _list = list.isEmpty ? _defaultFaqs() : list;
        _loading = false;
      });
    }
  }

  List<HelpEntity> _defaultFaqs() => [
        HelpEntity(
            question: 'How do I add a new item?',
            answer:
                'Navigate to Home â†’ Choose category â†’ Add Room â†’ Add Box â†’ Add Item.'),
        HelpEntity(
            question: 'How do fridge expiry alerts work?',
            answer:
                'When you add a fridge item, set its expiry date. The app schedules a local notification a day before expiry.'),
        HelpEntity(
            question: 'Can I search across all inventory?',
            answer: 'Yes, use the Search tab to look across rooms and items.'),
        HelpEntity(
            question: 'How do I delete my account?',
            answer:
                'Go to Profile â†’ Delete Account. All your data will be permanently removed.'),
      ];

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _list.length,
        itemBuilder: (context, i) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ExpansionTile(
              iconColor: Colors.white,
              collapsedIconColor: Colors.white,
              title: Text(_list[i].question,
                  style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600)),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: Text(_list[i].answer,
                      style:
                          const TextStyle(color: Colors.white70, height: 1.5)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
