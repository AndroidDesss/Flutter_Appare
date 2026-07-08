import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appare/categories/entity/catalog_entity.dart';
import 'package:appare/categories/view_model/catalog_view_model.dart';

class DynamicWholeSearchScreen extends StatefulWidget {
  const DynamicWholeSearchScreen({super.key});

  @override
  State<DynamicWholeSearchScreen> createState() => _WholeSearchFragmentState();
}

class _WholeSearchFragmentState extends State<DynamicWholeSearchScreen> {
  final _searchCtrl = TextEditingController();
  String _filter = 'ALL';
  List<SearchEntity> _results = [];
  bool _loading = false;

  final List<String> _filters = ['ALL', 'General', 'Dress', 'Fridge'];

  Future<void> _search(String query) async {
    if (query.isEmpty) {
      setState(() => _results = []);
      return;
    }
    final catalogVm = context.read<CatalogViewModel>();
    setState(() => _loading = true);
    final results = await catalogVm.search(
      query,
      _filter.toLowerCase() == 'all' ? '' : _filter.toLowerCase(),
    );
    setState(() {
      _results = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white24),
              ),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _search,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search items across inventory...',
                  hintStyle: TextStyle(color: Colors.white54),
                  prefixIcon: Icon(Icons.search, color: Colors.white70),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Filter chips
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                itemBuilder: (context, i) {
                  final selected = _filters[i] == _filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_filters[i]),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _filter = _filters[i]);
                        _search(_searchCtrl.text);
                      },
                      backgroundColor: Colors.white.withOpacity(0.15),
                      selectedColor: Colors.transparent,
                      side: BorderSide(
                          color: selected
                              ? Colors.transparent
                              : Colors.white24),
                      labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.white70,
                          fontWeight: FontWeight.w600),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white))
                  : _results.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off,
                                  color: Colors.white38, size: 60),
                              const SizedBox(height: 12),
                              const Text('Start searching...',
                                  style: TextStyle(color: Colors.white54)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _results.length,
                          itemBuilder: (_, i) {
                            final r = _results[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: (r.itemImage.isNotEmpty &&
                                            r.itemImage.startsWith('http'))
                                        ? CachedNetworkImage(
                                            imageUrl: r.itemImage,
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                            placeholder: (_, __) =>
                                                const _NoImage(),
                                            errorWidget: (_, __, ___) =>
                                                const _NoImage(),
                                          )
                                        : const _NoImage(),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(r.itemName,
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600)),
                                        if (r.keyword.isNotEmpty)
                                          Text(r.keyword,
                                              style: const TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoImage extends StatelessWidget {
  const _NoImage();
  @override
  Widget build(BuildContext context) => Container(
        width: 50,
        height: 50,
        color: Colors.white12,
        child: const Icon(Icons.image, color: Colors.white38),
      );
}
