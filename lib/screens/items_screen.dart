import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/auth_provider.dart';
import '../widgets/common.dart';
import 'item_form_screen.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  List<Item>? _items;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final items = await context.read<AuthProvider>().api.myItems();
      if (!mounted) return;
      setState(() => _items = items);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e is ApiException ? e.message : 'Something went wrong. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My items', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: () async {
            final saved = await Navigator.push<bool>(context,
                MaterialPageRoute(builder: (_) => const ItemFormScreen()));
            if (saved == true) _load();
          }, icon: const Icon(Icons.add)),
        ],
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_error != null) return ErrorState(message: _error!.toString(), onRetry: _load);
    if (_items == null) return const Center(child: CircularProgressIndicator());
    if (_items!.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No listings yet.',
        hint: 'Publish your first item so other students can borrow it.',
        action: FilledButton.icon(
          onPressed: () async {
            final saved = await Navigator.push<bool>(context,
                MaterialPageRoute(builder: (_) => const ItemFormScreen()));
            if (saved == true) _load();
          },
          icon: const Icon(Icons.add),
          label: const Text('Create listing'),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _items!.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final it = _items![i];
          return Card(
            child: ListTile(
              leading: it.imageUrl == null || it.imageUrl!.isEmpty
                  ? const Icon(Icons.inventory_2_outlined)
                  : Image.network(it.imageUrl!, width: 56, height: 56, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined)),
              title: Text(it.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${money(it.dailyRate)}/day · ${it.category}'),
              trailing: Switch(
                value: it.isActive,
                onChanged: (v) async {
                  final auth = context.read<AuthProvider>();
                  try {
                    await auth.api.setItemActive(it.itemId, v);
                    _load();
                  } on ApiException catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(content: Text(e.message)));
                  }
                },
              ),
              onTap: () async {
                final saved = await Navigator.push<bool>(context,
                    MaterialPageRoute(builder: (_) => ItemFormScreen(item: it)));
                if (saved == true) _load();
              },
            ),
          );
        },
      ),
    );
  }
}
