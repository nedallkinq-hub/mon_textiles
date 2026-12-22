import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/admin_screen.dart';
import 'screens/order_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MonTextilesApp());
}

class MonTextilesApp extends StatelessWidget {
  const MonTextilesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'شركة شيخ الزور - MON TEXTILES',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B365D),
        useMaterial3: true,
      ),
      home: const HomeGateScreen(),
    );
  }
}

class HomeGateScreen extends StatelessWidget {
  const HomeGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: const OrderScreen(),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.admin_panel_settings),
          label: const Text('الإدارة'),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AdminScreen()),
            );
          },
        ),
      ),
    );
  }
}
