import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'greenhouse_provider.dart';
import 'models.dart';
import 'chat_service.dart';
part 'dashboard.dart';
part 'controls.dart';
part 'assistant.dart';

const gap = SizedBox(height: 16), space = SizedBox(width: 12);
const green = Color(0xff087f5b),
    blue = Color(0xff3b82f6),
    red = Color(0xffef4444),
    amber = Color(0xfff59e0b);
String time(DateTime d) => DateFormat('HH:mm:ss').format(d);
String date(DateTime d) => DateFormat('d MMM yyyy · HH:mm:ss', 'fr').format(d);
Widget title(String s, [double size = 19]) => Text(
  s,
  style: TextStyle(
    fontWeight: FontWeight.w800,
    fontSize: size,
    letterSpacing: -.45,
  ),
);
Widget note(String s) =>
    Text(s, style: const TextStyle(fontSize: 13, height: 1.5));
Widget panel(List<Widget> items, {Color? color, double pad = 16}) => Card(
  elevation: 1,
  shadowColor: Colors.black12,
  color: color,
  margin: EdgeInsets.zero,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  child: Padding(
    padding: EdgeInsets.all(pad),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: items,
    ),
  ),
);
Widget page(List<Widget> items) => ListView(
  padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
  children: items,
);
Widget logo([double size = 46]) =>
    CustomPaint(size: Size.square(size), painter: _Drop());

class _Drop extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 48);
    c.drawPath(
      Path()
        ..moveTo(24, 1)
        ..cubicTo(17, 11, 5, 21, 5, 30)
        ..cubicTo(5, 53, 43, 53, 43, 30)
        ..cubicTo(43, 21, 31, 10, 24, 1),
      Paint()..color = green,
    );
    c.drawPath(
      Path()
        ..moveTo(14, 37)
        ..quadraticBezierTo(10, 23, 35, 18)
        ..quadraticBezierTo(33, 40, 17, 38)
        ..lineTo(29, 25),
      Paint()..color = const Color(0xffbbf7d0),
    );
  }

  @override
  bool shouldRepaint(_Drop old) => false;
}

class MainScreen extends StatefulWidget {
  final bool dark;
  final VoidCallback toggle;
  const MainScreen(this.dark, this.toggle, {super.key});
  @override
  State<MainScreen> createState() => _Main();
}

class _Main extends State<MainScreen> {
  int tab = 0;
  final bot = GlobalKey<_Chat>();
  void go(int index) {
    setState(() => tab = index);
    if (index == 2) {
      bot.currentState?.check();
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GreenhouseProvider>();
    final scheme = Theme.of(context).colorScheme;
    const names = [
      'Accueil',
      'Commande',
      'Assistant IA',
      'Historique',
      'À propos',
    ];
    const icons = [
      Icons.space_dashboard_rounded,
      Icons.tune_rounded,
      Icons.auto_awesome_rounded,
      Icons.history_rounded,
      Icons.info_outline_rounded,
    ];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: IndexedStack(
              index: tab,
              children: [
                dashboard(g, widget.dark, widget.toggle, () => go(1), () {
                  go(2);
                  bot.currentState?.ask(
                    'Pourquoi mon sol est-il sec ? Que faire pour ${g.id} ?',
                  );
                }),
                Controls(g),
                Assistant(g, () => go(1), key: bot),
                history(context, g),
                about(widget.dark, widget.toggle),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: scheme.surface,
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (int i = 0; i < 5; i++)
                Expanded(
                  child: Semantics(
                    selected: i == tab,
                    button: true,
                    child: InkWell(
                      onTap: () => go(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 2,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 48,
                              height: 34,
                              decoration: BoxDecoration(
                                color: i == 2
                                    ? green
                                    : i == tab
                                    ? scheme.primaryContainer
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                icons[i],
                                color: i == 2
                                    ? Colors.white
                                    : i == tab
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                names[i],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: i == tab
                                      ? scheme.primary
                                      : scheme.onSurfaceVariant,
                                  fontWeight: i == tab
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget about(bool dark, VoidCallback toggle) => page([
  Center(child: logo(76)),
  Center(child: title('AquaSense', 28)),
  const Center(child: Text('Version 1.0.0')),
  gap,
  panel([
    title('Ma mini-serre'),
    gap,
    const Text(
      'Suivez le climat de la serre, détectez un sol sec et expérimentez l’irrigation virtuelle.',
    ),
    gap,
    const Text(
      'Mesures et commandes simulées ; aucun capteur ni actionneur connecté.',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
  ]),
  gap,
  panel([
    title('ENIAD Berkane'),
    gap,
    const Text(
      'Filière Robotique et Objets Connectés\nModule Développement mobile multiplateforme\nEncadrant Pr. Mohamed Boudchiche',
    ),
    gap,
    title('Équipe'),
    for (int i = 1; i <= 4; i++)
      TextField(
        decoration: InputDecoration(
          hintText: 'Membre $i · Nom et contribution',
        ),
      ),
    note('Modifications conservées pendant cette session.'),
  ]),
  gap,
  panel([
    title('AquaBot et confidentialité'),
    gap,
    const Text(
      'AquaBot nécessite Internet. Chaque envoi transmet les mesures, les réglages, les événements récents et la conversation récente à l’API Groq via le serveur. Les commandes restent manuelles.',
    ),
    gap,
    note('Flutter · Dart · Provider · HTTP · Python · FastAPI · Groq'),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Mode sombre'),
      value: dark,
      onChanged: (_) => toggle(),
    ),
  ]),
]);
