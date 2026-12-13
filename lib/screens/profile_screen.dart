import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_provider.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              CircleAvatar(radius: 28, backgroundColor: cs.primaryContainer,
                  child: Text((user?.fullName.isNotEmpty ?? false) ? user!.fullName.substring(0, 1).toUpperCase() : '?',
                      style: TextStyle(fontSize: 20, color: cs.onPrimaryContainer, fontWeight: FontWeight.w800))),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user?.fullName ?? '—', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  Text(user?.email ?? '—', style: TextStyle(color: cs.outline)),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(children: [
            const ListTile(
              leading: Icon(Icons.badge_outlined),
              title: Text('Student account'),
              subtitle: Text('You can borrow and lend equipment.'),
            ),
            ListTile(
              leading: const Icon(Icons.schedule_outlined),
              title: Text(user == null ? '—' : 'Member since ${user.createdAt.year}'),
              subtitle: const Text('Thanks for sharing your gear!'),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () => signOut(context),
          icon: const Icon(Icons.logout),
          label: const Text('Log out'),
        ),
      ]),
    );
  }
}
