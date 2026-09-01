import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/menu_item.dart';
import '../providers/menu_provider.dart';
import '../theme/app_colors.dart';
import '../utils/currency.dart';
import '../utils/page_transitions.dart';
import 'item_detail_screen.dart';

/// Menu search. Matching results are logged to the 'search_stats'
/// collection (one doc per menu item id, incremented count) so the
/// super-admin dashboard can surface "most searched products".
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String? _lastLoggedQuery;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  List<MenuItem> _matchesFor(String query, MenuProvider menu) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return menu.allItems
        .where((i) => i.isAvailable && i.name.toLowerCase().contains(q))
        .toList();
  }

  void _onChanged(String value) {
    setState(() => _query = value);
    _debounce?.cancel();
    _debounce =
        Timer(const Duration(milliseconds: 500), () => _logSearch(value));
  }

  Future<void> _logSearch(String rawQuery) async {
    final query = rawQuery.trim().toLowerCase();
    if (query.length < 2 || query == _lastLoggedQuery || !mounted) return;

    final matches = _matchesFor(query, context.read<MenuProvider>());
    if (matches.isEmpty) return;
    _lastLoggedQuery = query;

    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    for (final item in matches.take(25)) {
      batch.set(
        db.collection('search_stats').doc(item.id),
        {
          'count': FieldValue.increment(1),
          'lastSearchedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
    try {
      await batch.commit();
    } catch (_) {
      // Non-critical — search still works even if the stat log fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final results = _matchesFor(_query, menu);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onChanged,
          style: const TextStyle(fontSize: 17, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search menu items…',
            border: InputBorder.none,
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        ),
      ),
      body: _query.trim().isEmpty
          ? const Center(
              child: Text(
                'Start typing to search the menu',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          : results.isEmpty
              ? const Center(
                  child: Text(
                    'No items match your search',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final item = results[index];
                    return ListTile(
                      leading:
                          Text(item.emoji, style: const TextStyle(fontSize: 26)),
                      title: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        item.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        formatPrice(item.priceInCents),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.priceAccent,
                        ),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        instantRoute((_) => ItemDetailScreen(itemId: item.id)),
                      ),
                    );
                  },
                ),
    );
  }
}
