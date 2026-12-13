import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_provider.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import 'shell.dart';

class WelcomeScreen extends StatelessWidget {
  final bool loggedIn;
  const WelcomeScreen({super.key, required this.loggedIn});

  @override
  Widget build(BuildContext context) {
    if (loggedIn) return const AppShell();
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 3),
              Icon(Icons.handshake, size: 96, color: cs.primary),
              const SizedBox(height: 16),
              Text('BorrowBox', textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                'Borrow campus equipment from other students.\nList your gear, request what you need.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: cs.outline),
              ),
              const Spacer(flex: 4),
              FilledButton(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                child: const Text('Log in'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const SignupScreen())),
                child: const Text('Create an account'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

void enterApp(BuildContext context) {
  Navigator.pushAndRemoveUntil(
      context, MaterialPageRoute(builder: (_) => const AppShell()), (_) => false);
}

Future<void> signOut(BuildContext context) async {
  await context.read<AuthProvider>().logout();
  if (context.mounted) {
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => const WelcomeScreen(loggedIn: false)), (_) => false);
  }
}
