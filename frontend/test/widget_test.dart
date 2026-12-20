import 'dart:convert';

import 'package:aquasense/main.dart';
import 'package:aquasense/models.dart';
import 'package:aquasense/greenhouse_provider.dart';
import 'package:aquasense/chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late GreenhouseProvider g;
  setUp(() => g = GreenhouseProvider());
  test('1 état initial', () {
    final r = g.currentReading!;
    expect(
      [
        r.temperature,
        r.airHumidity,
        r.soilHumidity,
        g.soilThreshold,
        g.pumpOn,
        g.isSoilDry,
        g.currentIndex,
      ],
      [24, 48, 42, 35, false, false, 0],
    );
    expect(g.events, isEmpty);
  });
  test('2 et 3 alerte puis retour', () {
    g.simulateNextReading();
    expect(g.currentReading!.soilHumidity, 25);
    expect(g.greenhouseStatus, 'Sol sec');
    g.simulateNextReading();
    expect(g.currentReading!.soilHumidity, 50);
    expect(g.isSoilDry, false);
    expect(g.events.first.type, EventType.normal);
  });
  for (final n in [20, 25]) {
    test('4 et 5 seuil $n', () {
      g.simulateNextReading();
      final r = g.currentReading;
      g.updateThreshold(n);
      expect(g.isSoilDry, false);
      expect(g.currentReading, same(r));
    });
  }
  test('6 et 7 pompe indépendante', () {
    final r = g.currentReading;
    g.togglePump();
    expect(g.pumpOn, true);
    expect(g.events.first.type, EventType.on);
    g.togglePump();
    expect(g.pumpOn, false);
    expect(g.events.first.type, EventType.off);
    expect(g.currentReading, same(r));
  });
  test('9 et 13 cycle et limite', () {
    for (final v in [42, 25, 50, 20, 42, 25, 50]) {
      expect(g.currentReading!.soilHumidity, v);
      g.simulateNextReading();
    }
    expect(g.recentReadings.length, 5);
  });
  test('10 et 20 bornes et dédoublonnage', () {
    g.updateThreshold(-1);
    expect(g.soilThreshold, 0);
    g.updateThreshold(101);
    expect(g.soilThreshold, 100);
    g.simulateNextReading();
    g.updateThreshold(90);
    expect(g.events.where((e) => e.type == EventType.dry).length, 1);
  });
  test('11 aucune donnée', () {
    g = GreenhouseProvider(available: false);
    expect(g.greenhouseStatus, 'Aucune donnée');
    expect(g.isSoilDry, false);
    g.simulateNextReading();
    expect(g.id, 'M1');
  });
  test('14 et 19 contexte actuel en lecture seule', () async {
    final api = ChatService(
      MockClient((req) async {
        final data = jsonDecode(req.body);
        expect(data['context'], g.getGreenhouseContext());
        expect(data['context']['measurement_id'], 'M2');
        return http.Response(
          '{"success":true,"reply":"test","pump_on":true}',
          200,
        );
      }),
    );
    g.simulateNextReading();
    final before = g.getGreenhouseContext();
    expect(await api.send('Analyse', g, []), 'test');
    expect(g.getGreenhouseContext(), before);
  });
  test('15 panne réseau', () async {
    await expectLater(
      ChatService(MockClient((_) async => throw http.ClientException('x')))
          .send('test', g, []),
      throwsA(offline),
    );
    g.simulateNextReading();
    expect(g.id, 'M2');
  });
  for (final width in [320, 390, 800]) {
    testWidgets('8 et 12 navigation à $width', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width.toDouble(), 720);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(const AquaSense());
      await t.pumpAndSettle();
      Future<void> tap(String label) async {
        final f = find.text(label).first;
        if (find.text(label).evaluate().isEmpty) {
          await t.drag(find.byType(ListView).first, const Offset(0, -350));
          await t.pumpAndSettle();
        }
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap('Simuler une mesure');
      expect(find.text('Sol sec'), findsWidgets);
      await tap('Commande');
      await tap('20 %');
      expect(find.text('Sol 25 % · État normal'), findsOneWidget);
      await tap('Historique');
      await tap('Vider');
      await tap('Confirmer');
      expect(find.text('Aucun événement'), findsOneWidget);
      await tap('Accueil');
      expect(find.text('Seuil · 20 %'), findsOneWidget);
      expect(find.text('25 %'), findsOneWidget);
      await tap('À propos');
      await tap('Assistant IA');
      expect(find.text('AquaBot'), findsOneWidget);
      await tap('Analyse ma serre');
      expect(find.text(offline), findsOneWidget);
      await tap('Commande');
      expect(find.byType(Slider), findsOneWidget);
    });
  }
}
