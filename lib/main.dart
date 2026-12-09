import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens.dart';
import 'store.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await TasbihStore.load();
  runApp(TasbihApp(store: store));
}

class TasbihApp extends StatelessWidget {
  const TasbihApp({super.key, required this.store});

  final TasbihStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.palette;
        return MaterialApp(
          title: 'تسبيح',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            brightness: Brightness.dark,
            fontFamily: 'Amiri',
            scaffoldBackgroundColor: p.background,
            colorScheme: ColorScheme.dark(
              primary: p.gold,
              onPrimary: const Color(0xFF3A2503),
              secondary: p.accent2,
              surface: p.surface,
              onSurface: warmWhite,
              outline: p.border,
            ),
            useMaterial3: true,
          ),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: HomeScreen(store: store),
          ),
        );
      },
    );
  }
}
