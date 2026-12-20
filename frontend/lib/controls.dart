part of 'screens.dart';

class Controls extends StatefulWidget {
  final GreenhouseProvider g;
  const Controls(this.g, {super.key});
  @override
  State<Controls> createState() => _Controls();
}

class _Controls extends State<Controls> {
  int? preview;
  @override
  Widget build(BuildContext context) {
    final g = widget.g,
        s = g.currentReading?.soilHumidity,
        v = preview ?? g.soilThreshold;
    return page([
      title('Commande', 27),
      note('Irrigation virtuelle'),
      gap,
      panel([
        Row(
          children: [
            Icon(
              Icons.water_rounded,
              size: 40,
              color: g.pumpOn ? blue : Colors.grey,
            ),
            space,
            Expanded(child: title(g.pumpLabel)),
            Switch(value: g.pumpOn, onChanged: (_) => g.togglePump()),
          ],
        ),
        gap,
        LinearProgressIndicator(
          value: g.pumpOn ? null : 0,
          color: blue,
          borderRadius: BorderRadius.circular(8),
        ),
        gap,
        note(
          g.pumpChanged == null
              ? 'Aucun changement'
              : 'Dernier changement · ${date(g.pumpChanged!)}',
        ),
      ]),
      gap,
      panel([
        title("Seuil d'humidité du sol"),
        gap,
        title('$v %', 34),
        Slider(
          value: v.toDouble(),
          max: 100,
          divisions: 100,
          label: '$v %',
          onChanged: (n) => setState(() => preview = n.round()),
          onChangeEnd: (n) {
            setState(() => preview = null);
            g.updateThreshold(n.round());
          },
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text('0 %'), Text('100 %')],
        ),
        gap,
        Wrap(
          spacing: 6,
          children: [
            for (final n in [20, 35, 50, 70])
              ChoiceChip(
                label: Text('$n %'),
                showCheckmark: false,
                selected: v == n,
                onSelected: (_) => g.updateThreshold(n),
              ),
          ],
        ),
        gap,
        Row(
          children: [
            Icon(Icons.grass, color: s != null && s < v ? red : green),
            space,
            Expanded(
              child: title(
                s == null
                    ? 'Aucune donnée'
                    : 'Sol $s % · ${s < v ? "Sol sec" : "État normal"}',
                16,
              ),
            ),
          ],
        ),
        gap,
        note(
          'Dernier réglage · ${g.soilThreshold} %\n${g.adjusted == null ? "Valeur initiale" : date(g.adjusted!)}',
        ),
      ]),
      gap,
      const ListTile(
        leading: Icon(Icons.info_outline),
        title: Text('Irrigation simulée'),
        subtitle: Text('La pompe virtuelle ne modifie pas les mesures.'),
      ),
    ]);
  }
}

Widget history(BuildContext context, GreenhouseProvider g) {
  final events = g.events;
  const icons = [
    Icons.sensors,
    Icons.warning_amber,
    Icons.check_circle_outline,
    Icons.water_drop,
    Icons.water_drop_outlined,
    Icons.tune,
  ];
  const colors = [blue, red, green, blue, Colors.blueGrey, amber];
  return Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(child: title('Historique', 25)),
            TextButton(
              onPressed: events.isEmpty
                  ? null
                  : () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('Vider l’historique ?'),
                          content: const Text(
                            'Les réglages et les mesures seront conservés.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(c),
                              child: const Text('Annuler'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(c, true),
                              child: const Text('Confirmer'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) {
                        g.clearHistory();
                      }
                    },
              child: const Text('Vider'),
            ),
          ],
        ),
      ),
      Expanded(
        child: events.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CustomPaint(size: Size(88, 98), painter: _Plant()),
                    gap,
                    title('Aucun événement'),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                itemCount: events.length,
                itemBuilder: (_, i) {
                  final e = events[i], k = e.type.index;
                  return IntrinsicHeight(
                    child: Row(
                      children: [
                        SizedBox(
                          width: 38,
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: colors[k].withValues(
                                  alpha: .12,
                                ),
                                child: Icon(
                                  icons[k],
                                  color: colors[k],
                                  size: 20,
                                ),
                              ),
                              if (i < events.length - 1)
                                const Expanded(child: VerticalDivider()),
                            ],
                          ),
                        ),
                        space,
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: panel([
                              title(e.description, 16),
                              note(date(e.timestamp)),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    ],
  );
}
