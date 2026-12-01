import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ktppsflutter/app_appearance.dart';
import 'package:ktppsflutter/msi/msi_screen.dart';
import 'package:ktppsflutter/msi/msi_service.dart';

class _RecordingService extends MsiService {
  final requests = <Map<String, dynamic>>[];
  Completer<void> result = Completer<void>();

  @override
  Future<void> saveData(Map<String, dynamic> payload) {
    requests.add(payload);
    return result.future;
  }
}

void main() {
  testWidgets(
    'a new entry uses investor defaults and saves the selected period',
    (t) async {
      final service = _RecordingService();
      await t.pumpWidget(
        MaterialApp(
          theme: AppPalette.forest.theme(Brightness.light),
          home: MsiScreen(service: service),
          routes: {
            '/report/msi': (_) => const Scaffold(body: Text('Report route')),
          },
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('CONTRIBUTION PERIOD'), findsOneWidget);
      expect(find.text('₹ 33,972.00'), findsOneWidget);
      await t.tap(find.byTooltip('Switch investor'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(CheckedPopupMenuItem<String>, 'Layan'));
      await t.pumpAndSettle();
      expect(find.text('Zerodha Coin'), findsNothing);
      expect(find.text('₹ 0.00'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('Month')));
      await t.pumpAndSettle();
      await t.tap(find.text('Mar').last);
      await t.pumpAndSettle();
      final field = find.byKey(const ValueKey('ind_jio_flexi'));
      await t.ensureVisible(field);
      await t.enterText(field, '1,200.50');
      await t.pumpAndSettle();
      expect(find.text('₹ 1,200.50'), findsOneWidget);
      expect(find.text('3 investments · ₹ 1,200.50'), findsOneWidget);
      await t.tap(find.byTooltip('MSI Reports'));
      await t.pumpAndSettle();
      expect(find.text('Report route'), findsOneWidget);
      t.state<NavigatorState>(find.byType(Navigator)).pop();
      await t.pumpAndSettle();
      await t.tap(find.text('Save'));
      await t.pump();
      expect(
        t.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(service.requests.single, {
        'type': 'msi',
        'action': 'add',
        'user_select': 'Layan',
        'month': 'Mar',
        'year': '${DateTime.now().year}',
        'ind_jio_flexi': 1200.5,
        'ind_bandhan_small': 0.0,
        'ind_ntpc_green': 0.0,
      });
      service.result.complete();
      await t.pumpAndSettle();
      expect(find.textContaining('Investment details saved'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'a narrow dark entry preserves edits in closed sections and after a failed update',
    (t) async {
      await t.binding.setSurfaceSize(const Size(320, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final service = _RecordingService();
      await t.pumpWidget(
        MaterialApp(
          theme: AppPalette.plum.theme(Brightness.dark),
          builder:
              (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(1.6)),
                child: child!,
              ),
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: TextButton(
                    onPressed:
                        () => Navigator.pushNamed(
                          context,
                          '/msi',
                          arguments: {
                            'user': 'Kalyan',
                            'month': 'Feb',
                            'year': '2024',
                            'navi_nifty': 77,
                            'ppf': 300,
                          },
                        ),
                    child: const Text('Edit record'),
                  ),
                ),
          ),
          routes: {'/msi': (_) => MsiScreen(service: service)},
        ),
      );
      await t.tap(find.text('Edit record'));
      await t.pumpAndSettle();
      expect(find.text('CONTRIBUTION PERIOD'), findsOneWidget);
      expect(find.text('77'), findsOneWidget);
      final schemes = find.widgetWithText(ExpansionTile, 'Govt. Schemes');
      await t.ensureVisible(schemes);
      await t.tap(find.text('Govt. Schemes'));
      await t.pumpAndSettle();
      final field = find.byKey(const ValueKey('ppf_account'));
      await t.ensureVisible(field);
      expect(t.widget<TextField>(field).controller!.text, '300');
      await t.enterText(field, '450');
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Govt. Schemes'));
      await t.tap(find.text('Govt. Schemes'));
      await t.pumpAndSettle();
      await t.tap(find.text('Update'));
      await t.pump();
      service.result.completeError(Exception('offline'));
      await t.pumpAndSettle();
      expect(find.textContaining('Failed to save data'), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      service.result = Completer<void>();
      await t.tap(find.text('Update'));
      await t.pump();
      expect(service.requests.length, 2);
      expect(service.requests.last, service.requests.first);
      final payload = service.requests.last;
      expect(payload, containsPair('action', 'update'));
      expect(payload, containsPair('month', 'Feb'));
      expect(payload, containsPair('year', '2024'));
      expect(payload, containsPair('coin_navi_nifty', 77.0));
      expect(payload, containsPair('ppf_account', 450.0));
      expect(payload, containsPair('nj_nippon_growth', 0.0));
      expect(payload, isNot(contains('ind_jio_flexi')));
      service.result.complete();
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );
}
