import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'screens/welcome_screen.dart';
import 'state/auth_provider.dart';
import 'state/theme.dart';

Future<void> main() async {
  
  await dotenv.load(fileName: '.env');
  runApp(const BorrowBoxApp());
}

class BorrowBoxApp extends StatelessWidget {
  const BorrowBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider()..restoreSession(),
      child: MaterialApp(
        title: 'BorrowBox',
        debugShowCheckedModeBanner: false,
        theme: BorrowBoxTheme.light(),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (auth.isRestoringSession) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return WelcomeScreen(loggedIn: auth.isAuthenticated);
          },
        ),
      ),
    );
  }
}
