import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/auth_provider.dart';
import '../widgets/common.dart';

class RequestBookingScreen extends StatefulWidget {
  final Item item;
  const RequestBookingScreen({super.key, required this.item});

  @override
  State<RequestBookingScreen> createState() => _RequestBookingScreenState();
}

class _RequestBookingScreenState extends State<RequestBookingScreen> {
  DateTime? _start;
  DateTime? _end;
  bool _busy = false;
  String? _error;

  int get _days => (_start == null || _end == null) ? 0 : _end!.difference(_start!).inDays + 1;
  double get _total => _days * widget.item.dailyRate;

  Future<void> _pick(bool isStart) async {
    final now = DateTime.now();
    final first = isStart ? now : (_start ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: first,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
        if (_end != null && _end!.isBefore(_start!)) _end = picked;
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (_start == null || _end == null) {
      setState(() => _error = 'Pick a start and end date.');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      await context.read<AuthProvider>().api.createBooking(
          itemId: widget.item.itemId, start: _start!, end: _end!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Request sent. The owner will review it.')));
        Navigator.pop(context, true);
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fmt = _formatDate;
    return Scaffold(
      appBar: AppBar(title: const Text('Request booking')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.item.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('${widget.item.category} · ${widget.item.pickupLocation}', style: TextStyle(color: cs.outline)),
              const SizedBox(height: 8),
              Text('${money(widget.item.dailyRate)} / day', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800, fontSize: 18)),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: OutlinedButton.icon(
            onPressed: () => _pick(true),
            icon: const Icon(Icons.today),
            label: Text(fmt(_start)),
          )),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.arrow_forward)),
          Expanded(child: OutlinedButton.icon(
            onPressed: () => _pick(_start != null ? false : true),
            icon: const Icon(Icons.event),
            label: Text(fmt(_end)),
          )),
        ]),
        if (_start != null && _end != null) ...[
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _line('Days (inclusive)', '$_days'),
                _line('Daily rate', money(widget.item.dailyRate)),
                const Divider(),
                _line('Estimated total', money(_total), bold: true),
                const SizedBox(height: 4),
                Text('The backend recalculates the total — this is an estimate.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.outline)),
              ]),
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 16),
          Text(_error!, style: TextStyle(color: cs.error)),
        ],
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Send request'),
          ),
        ),
      ),
    );
  }

  Widget _line(String k, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(k, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w800)),
        ]),
      );

  static String _formatDate(DateTime? d) =>
      d == null ? 'Select date' : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
