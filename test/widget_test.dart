import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pulsetrade/core/di/service_locator.dart';
import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/core/router/app_router.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:pulsetrade/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:pulsetrade/main.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> watchlistBox;
  late Box<dynamic> alertsBox;

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tempDir = await Directory.systemTemp.createTemp('pulsetrade_test_');
    Hive.init(tempDir.path);
    watchlistBox = await Hive.openBox<dynamic>(
      WatchlistLocalDataSource.watchlistBoxName,
    );
    alertsBox = await Hive.openBox<dynamic>(
      WatchlistLocalDataSource.alertsBoxName,
    );
  });

  tearDownAll(() async {
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    }
  });

  setUp(() async {
    await watchlistBox.clear();
    await alertsBox.clear();
    await ServiceLocator.init(
      watchlistBox: watchlistBox,
      alertsBox: alertsBox,
      useMockData: true,
    );
    await ServiceLocator.sl<WatchlistRepository>().getSavedPairSymbols();
    await ServiceLocator.sl<WatchlistRepository>().getAlerts();
  });

  tearDown(() async {
    await ServiceLocator.sl.reset();
  });

  group('Formatters', () {
    test('formats currency, percentage, and compact numbers consistently', () {
      expect(Formatters.currency(94280.5), r'$94,280.50');
      expect(Formatters.currency(0.3842), r'$0.3842');
      expect(Formatters.percentage(3.42), '+3.42%');
      expect(Formatters.percentage(-1.64), '-1.64%');
      expect(Formatters.compactNumber(28450000000, prefix: r'$'), r'$28.45B');
      expect(Formatters.compactNumber(685000000), '685.00M');
    });
  });

  group('Result', () {
    test('fold and map preserve success and failure semantics', () {
      const Result<int> ok = Success(21);
      final doubled = ok.map((v) => v * 2);
      expect(doubled.valueOrNull, 42);

      const Result<int> err = FailureResult(
        NetworkFailure(message: 'offline'),
      );
      expect(err.isFailure, isTrue);
      expect(
        err.fold(
          onFailure: (f) => f.message,
          onSuccess: (_) => 'ok',
        ),
        'offline',
      );
    });
  });

  testWidgets('PulseTrade renders 3-tab shell and switches tabs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(380, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = AppRouter.createRouter();
    await tester.pumpWidget(PulseTradeApp(router: router));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('PulseTrade'), findsOneWidget);
    expect(find.text('Simulated Stream'), findsOneWidget);
    expect(find.text('Markets'), findsOneWidget);
    expect(find.text('Trade'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Watchlist'),
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('BTC/USDT', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('BNB/USDT', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('BNBUSDT'), findsNothing);
    expect(find.text('Top Movers'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Trade'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Order Book'), findsOneWidget);
    expect(find.text('Set Price Alert'), findsOneWidget);
    expect(find.text('Stacked'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Watchlist'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Saved Pairs & Active Price Alerts'), findsOneWidget);
    expect(find.text('FAVORITED PAIRS (3)'), findsOneWidget);
    expect(find.text('ACTIVE'), findsOneWidget);

    // Dispose widget tree cleanly before tearDown resets GetIt & timers.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await ServiceLocator.sl.reset();
  });
}
