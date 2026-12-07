import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ktppsflutter/app_appearance.dart';
import 'package:ktppsflutter/main.dart';
import 'package:ktppsflutter/msi/msi_report_screen.dart';
import 'package:ktppsflutter/msi/msi_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Fixture extends MsiService {
  int reads = 0;
  bool offline = false;
  @override
  Future<dynamic> fetchReport() async {
    reads++;
    if (offline) throw Exception('offline');
    return [
      {
        'month': 'Jan',
        'year': 2024,
        'user_select': 'Kalyan',
        'coin_navi_nifty': 120,
      },
      {
        'month': 'Jan',
        'year': 2024,
        'user_select': 'Kalyan',
        'coin_navi_nifty': 30,
      },
      {
        'month': 'Feb',
        'year': 2024,
        'user_select': 'Kalyan',
        'ppf_account': 400,
      },
      {
        'month': 'Dec',
        'year': 2023,
        'user_select': 'Kalyan',
        'coin_dsp_nifty': 50,
      },
    ];
  }
}

class _ConsolidatedFixture extends MsiService {
  int reads = 0;
  bool offline = false;
  @override
  Future<dynamic> fetchReport() async {
    reads++;
    if (offline) throw Exception('offline');
    return [
      {
        'month': 'Feb',
        'year': 2024,
        'user_select': 'Kalyan',
        'ppf_account': 400,
      },
      {
        'month': 'Feb',
        'year': 2024,
        'user_select': 'Latha',
        'ind_jio_flexi': 100,
      },
    ];
  }
}

Future<void> _tap(WidgetTester t, Finder finder) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    await t.ensureVisible(finder);
    await t.pumpAndSettle();
  }
  await t.tap(finder);
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

void main() {
  testWidgets('settings recolor an open journal and restore on next launch', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({'darkMode': true});
    t.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    final service = _Fixture();

    Future<void> launchJournal() async {
      await t.pumpWidget(const KTAppsApp());
      await t.pump();
      t
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => MsiReportScreen(service: service),
            ),
          );
      await t.pumpAndSettle();
    }

    ColorScheme schemeAt(Finder finder) =>
        Theme.of(t.element(finder)).colorScheme;
    void expectJournal(AppPalette palette, Brightness brightness) {
      final expected = palette.theme(brightness).colorScheme;
      expect(schemeAt(find.byType(AppBar)), expected);
    }

    await launchJournal();
    expectJournal(AppPalette.indigo, Brightness.dark);
    await _tap(t, find.byTooltip('Previous month'));
    await _tap(t, find.byTooltip('Appearance settings'));
    await _tap(t, find.widgetWithText(ChoiceChip, 'Ocean'));
    await _tap(t, find.widgetWithText(ChoiceChip, 'Light'));
    await t.pageBack();
    await t.pumpAndSettle();
    expectJournal(AppPalette.ocean, Brightness.light);
    expect(find.text('Jan 2024'), findsOneWidget);
    expect(service.reads, 1);
    final primary =
        AppPalette.ocean.theme(Brightness.light).colorScheme.primary;
    expect(
      find.byWidgetPredicate((w) => w is ColoredBox && w.color == primary),
      findsWidgets,
    );

    await t.pumpWidget(const SizedBox.shrink());
    await launchJournal();
    expectJournal(AppPalette.ocean, Brightness.light);
    await _tap(t, find.byTooltip('Appearance settings'));
    await _tap(t, find.widgetWithText(ChoiceChip, 'System'));
    await t.pageBack();
    await t.pumpAndSettle();
    await _tap(t, find.text('History'));
    await _tap(t, find.text('Compare entries'));
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await t.pumpAndSettle();
    expect(
      schemeAt(find.byType(DataTable)),
      AppPalette.ocean.theme(Brightness.dark).colorScheme,
    );
    await _tap(t, find.text('Close'));
    expectJournal(AppPalette.ocean, Brightness.dark);
    expect(
      (await SharedPreferences.getInstance()).containsKey('darkMode'),
      isFalse,
    );
    expect(service.reads, 2);
  });

  testWidgets(
    'monthly statements, summary and archive use the same report rows',
    (t) async {
      await t.binding.setSurfaceSize(const Size(1150, 850));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final service = _Fixture();
      Object? editArgs;
      await t.pumpWidget(
        MaterialApp(
          home: MsiReportScreen(service: service),
          routes: {
            '/msi': (context) {
              editArgs = ModalRoute.of(context)?.settings.arguments;
              return Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Return'),
                ),
              );
            },
          },
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('MSI'), findsWidgets);
      expect(find.text('Feb 2024'), findsOneWidget);
      expect(find.text('CONTRIBUTION MIX'), findsOneWidget);
      expect(find.text('Rs. 550'), findsNothing);
      await _tap(t, find.byTooltip('Show summary totals'));
      expect(find.text('Rs. 600'), findsOneWidget);
      await _tap(t, find.byTooltip('Hide summary totals'));
      await _tap(t, find.byTooltip('Choose month'));
      await _tap(t, find.text('Dec 2023').last);
      expect(find.text('Dec 2023'), findsOneWidget);
      await _tap(t, find.byTooltip('Choose month'));
      await _tap(t, find.text('Feb 2024').last);
      await _tap(t, find.byTooltip('Previous month'));
      expect(find.text('Jan 2024'), findsOneWidget);
      await _tap(t, find.widgetWithText(ExpansionTile, 'Zerodha Coin'));
      expect(find.text('Navi Nifty 50'), findsOneWidget);
      expect(find.text('Rs. 150'), findsWidgets);
      expect(find.text('100% of platform'), findsOneWidget);
      await _tap(t, find.text('All Time'));
      expect(find.text('Across 3 recorded months'), findsOneWidget);
      expect(find.text('Rs. 400'), findsWidgets);
      await _tap(t, find.text('History'));
      expect(
        t.getTopLeft(find.text('Feb 2024')).dy,
        lessThan(t.getTopLeft(find.text('Jan 2024')).dy),
      );
      await _tap(t, find.widgetWithText(ChoiceChip, '2023'));
      expect(find.text('1 entry'), findsOneWidget);
      expect(find.text('Dec 2023'), findsOneWidget);
      expect(find.text('Feb 2024'), findsNothing);
      await _tap(t, find.widgetWithText(ChoiceChip, 'FY (Apr-Mar)'));
      expect(find.text('FY 2023-24'), findsWidgets);
      await _tap(t, find.widgetWithText(ChoiceChip, 'Year'));
      await _tap(t, find.text('Compare entries'));
      expect(find.byType(DataTable), findsOneWidget);
      expect(find.text('Zerodha Coin\nNavi Nifty 50'), findsOneWidget);
      await _tap(t, find.text('Close'));
      await _tap(t, find.widgetWithText(ChoiceChip, 'All years'));
      await _tap(t, find.text('Jan 2024'));
      await _tap(t, find.text('Edit record'));
      expect(editArgs, isNotNull);
      expect((editArgs as Map<String, dynamic>)['coin_navi_nifty'], 150.0);
      await _tap(t, find.text('Return'));
      expect(service.reads, 2);
      await _tap(t, find.byTooltip('Add investment'));
      expect(editArgs, isNull);
      await _tap(t, find.text('Return'));
      expect(service.reads, 3);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow dark journal supports large text, retry, and consolidated view',
    (t) async {
      await t.binding.setSurfaceSize(const Size(750, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final service = _ConsolidatedFixture()..offline = true;
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(useMaterial3: true),
          builder:
              (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(1.6),
                  disableAnimations: true,
                ),
                child: child!,
              ),
          home: MsiReportScreen(service: service),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Journal unavailable'), findsOneWidget);
      service.offline = false;
      await _tap(t, find.text('Try again'));
      expect(find.byTooltip('Refresh report'), findsOneWidget);
      expect(find.text('Feb 2024'), findsWidgets);
      await _tap(t, find.text('History'));
      await _tap(t, find.widgetWithText(ListTile, 'Feb 2024'));
      expect(find.text('Total contributed'), findsWidgets);
      await t.drag(find.byType(SingleChildScrollView).last, const Offset(0, -200));
      await t.pumpAndSettle();
      expect(find.text('INDMoney'), findsWidgets);
      await _tap(t, find.text('Close'));
      expect(t.takeException(), isNull);
    },
  );
}
