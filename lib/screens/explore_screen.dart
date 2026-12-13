import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/auth_provider.dart';
import '../widgets/common.dart';
import 'item_details_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  List<Item>? _items;
  String _query = '';
  Object? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final api = context.read<AuthProvider>().api;
      final items = await api.browse(search: _query.isEmpty ? null : _query);
      if (!mounted) return;
      setState(() => _items = items);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e is ApiException ? e.message : 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Explore', style: TextStyle(fontWeight: FontWeight.w800, color: cs.onSurface)),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) { _query = v; _debouncedLoad(); },
              decoration: fieldDecoration('Search equipment by title', icon: Icons.search),
            ),
          ),
          Expanded(child: _body()),
        ]),
      ),
    );
  }

  Widget _body() {
    if (_error != null) return ErrorState(message: _error!.toString(), onRetry: _load);
    if (_loading && _items == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final items = _items ?? const <Item>[];
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: _query.isEmpty ? 'No equipment found yet.' : 'No equipment found. Try another search.',
        hint: _query.isEmpty ? 'Once students publish listings they appear here.' : 'Check the spelling or try a shorter term.',
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 340, childAspectRatio: 0.72, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: items.length,
      itemBuilder: (context, i) => ItemCard(
        item: items[i],
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => ItemDetailsScreen(itemId: items[i].itemId))),
      ),
    );
  }

  void _debouncedLoad() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _load);
  }

  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
