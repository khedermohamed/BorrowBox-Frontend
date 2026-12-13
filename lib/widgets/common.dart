import 'package:flutter/material.dart';

import '../models/models.dart';
import 'package:intl/intl.dart';

class BookingStatusChip extends StatelessWidget {
  final String status;
  const BookingStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final cfg = _config(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: cfg.color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(cfg.icon, size: 14, color: cfg.color),
        const SizedBox(width: 4),
        Text(status, style: TextStyle(color: cfg.color, fontWeight: FontWeight.w700, fontSize: 12)),
      ]),
    );
  }

  static ({IconData icon, Color color}) _config(String s) => switch (s) {
        'REQUESTED' => (icon: Icons.schedule, color: const Color(0xFF8A6D00)),
        'APPROVED' => (icon: Icons.check_circle_outline, color: const Color(0xFF1B5E20)),
        'REJECTED' => (icon: Icons.block, color: const Color(0xFFB3261E)),
        'CANCELLED' => (icon: Icons.cancel_outlined, color: const Color(0xFF6D6D6D)),
        'ACTIVE' => (icon: Icons.autorenew, color: const Color(0xFF00639B)),
        'COMPLETED' => (icon: Icons.task_alt, color: const Color(0xFF35685E)),
        _ => (icon: Icons.help_outline, color: Colors.grey),
      };
}

String money(double v) => NumberFormat.currency(symbol: '', decimalDigits: 2).format(v).trim();

class ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback onTap;
  const ItemCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: item.imageUrl == null || item.imageUrl!.isEmpty
                ? Container(
                    color: cs.surfaceContainerHighest,
                    child: Icon(Icons.inventory_2_outlined, size: 48, color: cs.outline))
                : Image.network(item.imageUrl!, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        color: cs.surfaceContainerHighest,
                        child: Icon(Icons.broken_image_outlined, size: 48, color: cs.outline))),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('${item.category} · ${item.pickupLocation}',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.outline)),
              const SizedBox(height: 8),
              Row(children: [
                Text('${money(item.dailyRate)}/day',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: cs.primary, fontWeight: FontWeight.w800)),
                const Spacer(),
                if (item.openBookingCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('${item.openBookingCount} open',
                        style: TextStyle(color: cs.onPrimaryContainer, fontWeight: FontWeight.w700, fontSize: 11)),
                  ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? hint;
  final Widget? action;
  const EmptyState({super.key, required this.icon, required this.title, this.hint, this.action});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 64, color: cs.outline),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(hint!, textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.outline)),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ]),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorState({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off, size: 64, color: Color(0xFFB3261E)),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
        ]),
      ),
    );
  }
}

InputDecoration fieldDecoration(String label, {String? hint, IconData? icon, Widget? suffix}) => InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      suffixIcon: suffix,
    );
