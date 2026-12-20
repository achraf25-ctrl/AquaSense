import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens.dart';
import 'greenhouse_provider.dart';

void main() => runApp(const AquaSense());

class AquaSense extends StatefulWidget {
  const AquaSense({super.key});
  @override
  State<AquaSense> createState() => _AppState();
}

class _AppState extends State<AquaSense> {
  bool dark = false;
  @override
  Widget build(BuildContext context) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xff087f5b),
          brightness: dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: dark ? const Color(0xff66e7bb) : const Color(0xff087f5b),
          onPrimary: dark ? Colors.black : Colors.white,
          surface: dark ? const Color(0xff18352e) : Colors.white,
          onSurface: dark ? Colors.white : const Color(0xff102a23),
        );
    return ChangeNotifierProvider(
      create: (_) => GreenhouseProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AquaSense',
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          colorScheme: scheme,
          scaffoldBackgroundColor: dark
              ? const Color(0xff0d211d)
              : const Color(0xfff6f8f7),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        home: MainScreen(dark, () => setState(() => dark = !dark)),
      ),
    );
  }
}
