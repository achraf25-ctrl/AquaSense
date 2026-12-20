part of 'screens.dart';

class Assistant extends StatefulWidget {
  final GreenhouseProvider g;
  final VoidCallback controls;
  const Assistant(this.g, this.controls, {super.key});
  @override
  State<Assistant> createState() => _Chat();
}

class _Chat extends State<Assistant> {
  final input = TextEditingController(),
      scroll = ScrollController(),
      service = ChatService();
  final messages = <ChatMessage>[];
  String status = 'Vérification…';
  String? error;
  bool busy = false;
  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    service.client.close();
    super.dispose();
  }

  Future<void> check() async {
    final s = await service.health();
    if (mounted) {
      setState(() => status = s);
    }
  }

  void bottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (scroll.hasClients) {
      scroll.animateTo(
        scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
  });
  Future<void> ask(String raw, {bool retry = false}) async {
    final text = raw.trim();
    if (text.isEmpty || busy) {
      return;
    }
    if (error != null) {
      messages.removeLast();
    }
    final history = List.of(messages);
    setState(() {
      messages.add(ChatMessage('user', text));
      busy = true;
      error = null;
      if (!retry && raw == input.text) {
        input.clear();
      }
    });
    bottom();
    try {
      final answer = await service.send(text, widget.g, history);
      messages.add(ChatMessage('assistant', answer));
    } catch (e) {
      error = e.toString();
    }
    if (!mounted) {
      return;
    }
    setState(() => busy = false);
    bottom();
    check();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.g,
        r = g.currentReading,
        scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 6),
          child: Row(
            children: [
              Stack(
                children: [
                  logo(),
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: Icon(Icons.auto_awesome, size: 16, color: amber),
                  ),
                ],
              ),
              space,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title('AquaBot', 23),
                    note('Assistant intelligent de votre serre'),
                    note(status),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Actualiser la connexion',
                onPressed: check,
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                tooltip: 'Effacer la conversation',
                onPressed: busy
                    ? null
                    : () => setState(() {
                        messages.clear();
                        error = null;
                        input.clear();
                      }),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            controller: scroll,
            padding: const EdgeInsets.all(16),
            children: [
              panel([
                title(
                  r == null
                      ? 'Aucune donnée'
                      : '${g.id}   ·   ${r.temperature.toInt()} °C   ·   Air ${r.airHumidity} %   ·   Sol ${r.soilHumidity} %',
                  15,
                ),
                note('Seuil ${g.soilThreshold} % · ${g.pumpLabel}'),
              ], color: scheme.primaryContainer),
              gap,
              panel([
                note('Accueil local · AquaBot'),
                const SizedBox(height: 6),
                const Text(
                  "Bonjour ! Je suis AquaBot, votre assistant intelligent. Je peux analyser les mesures de votre serre, expliquer les alertes et vous conseiller sur l'irrigation.",
                ),
              ]),
              gap,
              Wrap(
                spacing: 6,
                children: [
                  for (final q in [
                    'Analyse ma serre',
                    'Pourquoi mon sol est-il sec ?',
                    'Dois-je activer la pompe ?',
                    'Quel seuil me conseilles-tu ?',
                    'Résume les dernières mesures',
                    'Explique-moi les alertes',
                  ])
                    ActionChip(
                      label: Text(q, softWrap: true),
                      onPressed: busy ? null : () => ask(q),
                    ),
                ],
              ),
              for (final m in messages) bubble(m, scheme),
              if (busy) const LinearProgressIndicator(),
              if (error != null)
                panel([
                  Text(error!),
                  TextButton(
                    onPressed: () => ask(messages.last.content, retry: true),
                    child: const Text('Réessayer'),
                  ),
                ]),
              if (g.isSoilDry || messages.isNotEmpty)
                TextButton(
                  onPressed: widget.controls,
                  child: const Text('Voir les commandes'),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: input,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 2000,
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    hintText: 'Votre question…',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              space,
              IconButton.filled(
                tooltip: 'Envoyer',
                onPressed: busy ? null : () => ask(input.text),
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget bubble(ChatMessage m, ColorScheme scheme) {
    final mine = m.role == 'user';
    return Padding(
      padding: EdgeInsets.only(
        top: 12,
        bottom: 8,
        left: mine ? 38 : 0,
        right: mine ? 0 : 38,
      ),
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          decoration: BoxDecoration(
            color: mine ? green : scheme.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                m.content,
                style: TextStyle(color: mine ? Colors.white : scheme.onSurface),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    time(m.timestamp),
                    style: TextStyle(
                      fontSize: 12,
                      color: mine ? Colors.white : scheme.onSurfaceVariant,
                    ),
                  ),
                  if (!mine)
                    IconButton(
                      tooltip: 'Copier',
                      onPressed: () =>
                          Clipboard.setData(ClipboardData(text: m.content)),
                      icon: const Icon(Icons.copy, size: 18),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
