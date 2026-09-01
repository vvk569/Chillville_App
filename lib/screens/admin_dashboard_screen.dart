import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../providers/menu_provider.dart';
import '../providers/order_provider.dart';
import '../theme/app_colors.dart';
import '../utils/currency.dart';

class _RankedStat {
  final String label;
  final String value;
  const _RankedStat({required this.label, required this.value});
}

/// Super-user-only analytics: most-ordered products, most-searched
/// products, and repeat customers (grouped by phone number, since orders
/// aren't tied to a user account and guest checkout is allowed).
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _loadingSearchStats = true;
  List<_RankedStat> _searchStats = [];

  @override
  void initState() {
    super.initState();
    context.read<OrderProvider>().startListening();
    _loadSearchStats();
  }

  @override
  void dispose() {
    context.read<OrderProvider>().stopListening();
    super.dispose();
  }

  Future<void> _loadSearchStats() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('search_stats')
          .orderBy('count', descending: true)
          .limit(10)
          .get();
      if (!mounted) return;
      final menu = context.read<MenuProvider>();
      setState(() {
        _searchStats = snap.docs.map((d) {
          final int count = (d.data()['count'] as num?)?.toInt() ?? 0;
          final name = menu.getItemById(d.id)?.name ?? d.id;
          return _RankedStat(
            label: name,
            value: '$count search${count == 1 ? '' : 'es'}',
          );
        }).toList();
        _loadingSearchStats = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingSearchStats = false);
    }
  }

  List<_RankedStat> _topOrderedProducts(List<Order> orders) {
    final counts = <String, int>{};
    for (final order in orders) {
      if (order.status == OrderStatus.cancelled) continue;
      for (final item in order.items) {
        counts[item.name] = (counts[item.name] ?? 0) + item.quantity;
      }
    }
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries
        .take(10)
        .map((e) => _RankedStat(label: e.key, value: '${e.value} sold'))
        .toList();
  }

  List<_RankedStat> _repeatCustomers(List<Order> orders) {
    final byPhone = <String, List<Order>>{};
    for (final order in orders) {
      final phone = order.customerPhone.trim();
      if (phone.isEmpty) continue;
      byPhone.putIfAbsent(phone, () => []).add(order);
    }
    final repeatEntries = byPhone.entries.where((e) => e.value.length > 1).toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    return repeatEntries.take(10).map((e) {
      final forPhone = e.value..sort((a, b) => b.placedAt.compareTo(a.placedAt));
      final totalSpent = forPhone.fold(0, (s, o) => s + o.totalInCents);
      return _RankedStat(
        label: '${forPhone.first.customerName}  (${e.key})',
        value: '${forPhone.length} orders · ${formatPrice(totalSpent)}',
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(
              fontFamily: 'PlayfairDisplay', fontWeight: FontWeight.w700),
        ),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          final orders = orderProvider.orders;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            children: [
              _StatSection(
                title: '🔥  Most Ordered Products',
                emptyMessage: 'No orders yet.',
                stats: _topOrderedProducts(orders),
              ),
              const SizedBox(height: 20),
              _StatSection(
                title: '🔍  Most Searched Products',
                emptyMessage:
                    _loadingSearchStats ? 'Loading…' : 'No searches logged yet.',
                stats: _searchStats,
              ),
              const SizedBox(height: 20),
              _StatSection(
                title: '🔁  Repeat Customers',
                emptyMessage: 'No repeat customers yet.',
                stats: _repeatCustomers(orders),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatSection extends StatelessWidget {
  final String title;
  final String emptyMessage;
  final List<_RankedStat> stats;

  const _StatSection({
    required this.title,
    required this.emptyMessage,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'PlayfairDisplay',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (stats.isEmpty)
            Text(
              emptyMessage,
              style:
                  const TextStyle(fontSize: 13, color: AppColors.textMuted),
            )
          else
            for (int i = 0; i < stats.length; i++) _StatRow(rank: i + 1, stat: stats[i]),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final int rank;
  final _RankedStat stat;

  const _StatRow({required this.rank, required this.stat});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Text(
              '$rank',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              stat.label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            stat.value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.cta,
            ),
          ),
        ],
      ),
    );
  }
}
