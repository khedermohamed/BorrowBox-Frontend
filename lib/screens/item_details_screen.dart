import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/auth_provider.dart';
import '../widgets/common.dart';
import 'request_booking_screen.dart';

class ItemDetailsScreen extends StatefulWidget {
  final String itemId;
  const ItemDetailsScreen({super.key, required this.itemId});

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  Item? _item;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final item = await context.read<AuthProvider>().api.item(widget.itemId);
      if (!mounted) return;
      setState(() => _item = item);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e is ApiException ? e.message : 'Something went wrong. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    if (_error != null) {
      return Scaffold(appBar: AppBar(), body: ErrorState(message: _error!.toString(), onRetry: _load));
    }
    if (_item == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    final item = _item!;
    final isOwn = auth.user?.userId == item.ownerId;
    return Scaffold(
      appBar: AppBar(title: const Text('Item details')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: item.imageUrl == null || item.imageUrl!.isEmpty
                  ? Container(color: cs.surfaceContainerHighest, child: Icon(Icons.inventory_2_outlined, size: 72, color: cs.outline))
                  : Image.network(item.imageUrl!, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                          color: cs.surfaceContainerHighest, child: Icon(Icons.broken_image_outlined, size: 72, color: cs.outline))),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Row(children: [
                  BookingStatusChip(status: item.isActive ? 'ACTIVE' : 'COMPLETED'),
                  const SizedBox(width: 8),
                  Text('Owned by ${item.ownerName}', style: TextStyle(color: cs.outline)),
                ]),
                const Divider(height: 32),
                _row(Icons.sell_outlined, 'Daily rate', '${money(item.dailyRate)} / day'),
                _row(Icons.category_outlined, 'Category', item.category),
                _row(Icons.place_outlined, 'Pickup location', item.pickupLocation),
                _row(Icons.description_outlined, 'Description', item.description.isEmpty ? '—' : item.description),
                if (item.openBookingCount > 0)
                  _row(Icons.schedule, 'Open requests', '${item.openBookingCount} pending'),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: (isOwn || !item.isActive) ? null : () async {
              final created = await Navigator.push<bool>(context,
                  MaterialPageRoute(builder: (_) => RequestBookingScreen(item: item)));
              if (created == true) _load();
            },
            icon: const Icon(Icons.event_available),
            label: Text(isOwn
                ? 'This is your listing'
                : item.isActive ? 'Request to borrow' : 'Listing inactive'),
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          SizedBox(width: 110, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value)),
        ]),
      );
}
