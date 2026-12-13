import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/auth_provider.dart';
import '../widgets/common.dart';

class BookingDetailsScreen extends StatefulWidget {
  final String bookingId;
  const BookingDetailsScreen({super.key, required this.bookingId});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  Booking? _booking;
  Object? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final b = await context.read<AuthProvider>().api.booking(widget.bookingId);
      if (!mounted) return;
      setState(() => _booking = b);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e is ApiException ? e.message : 'Something went wrong. Please try again.');
    }
  }

  Future<void> _action(String action, {String? confirmText}) async {
    if (_busy) return;
    if (confirmText != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Are you sure?'),
          content: Text(confirmText),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Back')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm')),
          ],
        ),
      );
      if (ok != true) return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    final auth = context.read<AuthProvider>();
    try {
      final result = action == 'cancel'
          ? await auth.api.cancelBooking(widget.bookingId)
          : await auth.api.ownerAction(widget.bookingId, action);
      if (!mounted) return;
      setState(() => _booking = result);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking is now ${result.status}.')));
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      _load();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Something went wrong. Please try again.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    if (_error != null) {
      return Scaffold(appBar: AppBar(title: const Text('Booking')), body: ErrorState(message: _error!.toString(), onRetry: _load));
    }
    if (_booking == null) {
      return Scaffold(appBar: AppBar(title: const Text('Booking')), body: const Center(child: CircularProgressIndicator()));
    }
    final b = _booking!;
    final isOwner = auth.user?.userId != b.borrowerId; 
    return Scaffold(
      appBar: AppBar(title: Text(isOwner ? 'Request details' : 'My booking')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(b.itemTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
                  BookingStatusChip(status: b.status),
                ]),
                const SizedBox(height: 12),
                _row(Icons.person_outline, isOwner ? 'Borrower' : 'Owner view', isOwner ? b.borrowerName : 'You are the borrower'),
                _row(Icons.today, 'Dates', '${_fmt(b.startDate)} → ${_fmt(b.endDate)} (${b.dayCount} days)'),
                const Divider(),
                _row(Icons.payments_outlined, 'Daily rate', money(b.agreedDailyRate)),
                _row(Icons.calculate_outlined, 'Total', money(b.totalAmount), bold: true),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          ..._actions(b, isOwner, cs),
        ]),
      ),
    );
  }

  List<Widget> _actions(Booking b, bool isOwner, ColorScheme cs) {
    if (isOwner) {
      switch (b.status) {
        case 'REQUESTED':
          return [
            Row(children: [
              Expanded(child: FilledButton.icon(
                onPressed: _busy ? null : () => _action('approve'),
                icon: const Icon(Icons.check), label: const Text('Approve'))),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _action('reject', confirmText: 'Reject this request?'),
                icon: const Icon(Icons.close), label: const Text('Reject'))),
            ]),
            const SizedBox(height: 8),
            Text('After approving, mark the item picked up on handover day.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.outline)),
          ];
        case 'APPROVED':
          return [
            FilledButton.icon(onPressed: _busy ? null : () => _action('pickup'),
                icon: const Icon(Icons.outbox), label: const Text('Mark as picked up')),
          ];
        case 'ACTIVE':
          return [
            FilledButton.icon(onPressed: _busy ? null : () => _action('return'),
                icon: const Icon(Icons.assignment_turned_in), label: const Text('Mark as returned')),
          ];
        default:
          return [
            Text('This booking is ${b.status}. No further actions are available.',
                style: TextStyle(color: cs.outline)),
          ];
      }
    }
    
    if (b.status == 'REQUESTED') {
      return [
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _action('cancel', confirmText: 'Cancel this request?'),
          icon: const Icon(Icons.cancel_outlined),
          label: const Text('Cancel request'),
        ),
      ];
    }
    return [
      Text('Status: ${b.status}. The owner manages the next step.',
          style: TextStyle(color: cs.outline)),
    ];
  }

  Widget _row(IconData icon, String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          SizedBox(width: 110, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w400))),
        ]),
      );

  static String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
