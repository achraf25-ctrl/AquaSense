part of 'screens.dart';

Widget dashboard(
  GreenhouseProvider g,
  bool dark,
  VoidCallback toggle,
  VoidCallback controls,
  VoidCallback ask,
) {
  final r = g.currentReading, dry = g.isSoilDry;
  return page([
    Row(
      children: [
        logo(),
        space,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title('AquaSense', 25),
              note(
                'Ma mini-serre · ${DateFormat("d MMM", "fr").format(DateTime.now())}',
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Changer de thème',
          onPressed: toggle,
          icon: Icon(
            dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
      ],
    ),
    gap,
    panel(
      [
        Row(
          children: [
            Expanded(
              child: DefaultTextStyle(
                style: const TextStyle(color: Colors.white),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r == null
                          ? 'EN ATTENTE'
                          : '${g.id}   •   ${time(r.timestamp)}',
                      style: const TextStyle(
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    title(g.greenhouseStatus, 25),
                    gap,
                    Row(
                      children: [
                        Icon(
                          Icons.water_drop_outlined,
                          color: g.pumpOn
                              ? Colors.lightBlueAccent
                              : Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Flexible(child: note(g.pumpLabel)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const CustomPaint(size: Size(88, 98), painter: _Plant()),
          ],
        ),
      ],
      color: r == null
          ? Colors.blueGrey.shade700
          : dry
          ? const Color(0xff934007)
          : const Color(0xff064e3b),
      pad: 20,
    ),
    gap,
    if (dry) ...[
      panel([
        title('Sol sec', 18),
        const Text("L'humidité du sol est inférieure au seuil configuré."),
        note('Sol ${r!.soilHumidity} % · Seuil ${g.soilThreshold} %'),
        Wrap(
          children: [
            TextButton(
              onPressed: controls,
              child: const Text('Voir les commandes'),
            ),
            TextButton(onPressed: ask, child: const Text("Demander à l'IA")),
          ],
        ),
      ], color: dark ? const Color(0xff512917) : const Color(0xffffedd5)),
      gap,
    ],
    title('Mesures actuelles'),
    const SizedBox(height: 10),
    sensor('Température', r?.temperature, Icons.thermostat_rounded, amber),
    const SizedBox(height: 10),
    sensor(
      "Humidité de l'air",
      r?.airHumidity.toDouble(),
      Icons.water_drop_outlined,
      blue,
    ),
    const SizedBox(height: 10),
    sensor(
      'Humidité du sol',
      r?.soilHumidity.toDouble(),
      Icons.grass_rounded,
      dry ? red : const Color(0xff16a34a),
      g.soilThreshold,
    ),
    gap,
    FilledButton.icon(
      onPressed: g.simulateNextReading,
      icon: const Icon(Icons.sync),
      label: const Text('Simuler une mesure'),
    ),
    gap,
    title('Dernières mesures'),
    const SizedBox(height: 10),
    if (r == null) note('Aucune donnée'),
    for (final item in g.recentReadings.reversed)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: panel([
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              note(time(item.timestamp)),
              Text('${item.temperature.toInt()} °C'),
              Text('Air ${item.airHumidity} %'),
              Text('Sol ${item.soilHumidity} %'),
            ],
          ),
        ], pad: 12),
      ),
  ]);
}

Widget sensor(
  String label,
  double? value,
  IconData icon,
  Color color, [
  int? threshold,
]) {
  final temp = color == amber;
  return panel([
    TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOut,
      tween: Tween(end: value ?? 0),
      builder: (_, v, child) => Row(
        children: [
          SizedBox.square(
            dimension: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .11),
                    shape: BoxShape.circle,
                  ),
                ),
                if (!temp && value != null)
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: v / 100,
                      color: color,
                      strokeWidth: 3,
                      backgroundColor: color.withValues(alpha: .15),
                    ),
                  ),
                if (threshold != null)
                  Transform.rotate(
                    angle: math.pi * 2 * threshold / 100,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(width: 4, height: 7, color: color),
                    ),
                  ),
                Icon(icon, color: color),
              ],
            ),
          ),
          space,
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                if (threshold != null) note('Seuil · $threshold %'),
              ],
            ),
          ),
          Flexible(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                child: title(
                  value == null
                      ? '—'
                      : temp
                      ? '${v.toStringAsFixed(1).replaceFirst(".", ",")} °C'
                      : '${v.round()} %',
                  26,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ]);
}

class _Plant extends CustomPainter {
  const _Plant();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = Colors.white12;
    c.drawCircle(const Offset(44, 46), 43, p);
    p
      ..color = const Color(0xffa7f3d0)
      ..strokeWidth = 3;
    c.drawLine(const Offset(44, 77), const Offset(44, 27), p);
    for (int i = 0; i < 4; i++) {
      c.save();
      c.translate(44, 68 - i * 12);
      c.scale(i.isEven ? 1 : -1, 1);
      p.color = i.isEven ? const Color(0xff34d399) : const Color(0xffa7f3d0);
      c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(1, -22, 31, -23)
          ..quadraticBezierTo(28, 0, 0, 0),
        p,
      );
      c.restore();
    }
    c.drawPath(
      Path()
        ..moveTo(24, 71)
        ..lineTo(64, 71)
        ..lineTo(59, 94)
        ..lineTo(29, 94)
        ..close(),
      p..color = const Color(0xfffcd6a0),
    );
    c.drawRRect(
      RRect.fromLTRBR(21, 68, 67, 76, const Radius.circular(3)),
      p..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_Plant old) => false;
}
