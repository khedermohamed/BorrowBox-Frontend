
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/auth_provider.dart';
import '../widgets/common.dart';
import 'booking_details_screen.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs =
      TabController(length: 2, vsync: this);

  List<Booking>? _mine;
  List<Booking>? _incoming;

  Object? _mineError;
  Object? _incomingError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final api = context.read<AuthProvider>().api;

    if (mounted) {
      setState(() {
        _mineError = null;
        _incomingError = null;
      });
    }

    try {
      final m = await api.myBookings();

      if (mounted) {
        setState(() => _mine = m);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _mineError =
              e is ApiException ? e.message : 'Load failed.';
        });
      }
    }

    try {
      final i = await api.incomingBookings();

      if (mounted) {
        setState(() => _incoming = i);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _incomingError =
              e is ApiException ? e.message : 'Load failed.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bookings',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'My requests'),
            Tab(text: 'Incoming'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _list(
            _mine,
            _mineError,
            isOwnerView: false,
          ),
          _list(
            _incoming,
            _incomingError,
            isOwnerView: true,
          ),
        ],
      ),
    );
  }

  Widget _list(
    List<Booking>? data,
    Object? error, {
    required bool isOwnerView,
  }) {
    if (error != null) {
      return ErrorState(
        message: error.toString(),
        onRetry: _load,
      );
    }

    if (data == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (data.isEmpty) {
      return EmptyState(
        icon: isOwnerView
            ? Icons.inbox_outlined
            : Icons.event_busy,
        title: isOwnerView
            ? 'No incoming requests.'
            : 'No booking requests yet.',
        hint: isOwnerView
            ? 'Requests for your items appear here.'
            : 'Find equipment in Explore and request it.',
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: data.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final b = data[i];

          return Card(
            child: ListTile(
              leading: BookingStatusChip(
                status: b.status,
              ),
              title: Text(
                b.itemTitle.isEmpty
                    ? 'Booking'
                    : b.itemTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                isOwnerView
                    ? 'From ${b.borrowerName.isEmpty ? 'student' : b.borrowerName} · ${_fmtDate(b.startDate)} → ${_fmtDate(b.endDate)}'
                    : '${_fmtDate(b.startDate)} → ${_fmtDate(b.endDate)} · ${money(b.totalAmount)}',
              ),
              trailing: const Icon(
                Icons.chevron_right,
              ),
              onTap: () async {
                final changed =
                    await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingDetailsScreen(
                      bookingId: b.bookingId,
                    ),
                  ),
                );

                if (changed == true && mounted) {
                  _load();
                }
              },
            ),
          );
        },
      ),
    );
  }

  static String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
