import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pulsetrade/core/di/service_locator.dart';
import 'package:pulsetrade/core/router/app_router.dart';
import 'package:pulsetrade/core/theme/app_theme.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_bloc.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_event.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_bloc.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_event.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await ServiceLocator.init();

  runApp(const PulseTradeApp());
}

class PulseTradeApp extends StatelessWidget {
  const PulseTradeApp({
    super.key,
    this.router,
  });

  final GoRouter? router;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MarketsBloc>(
          lazy: false,
          create: (_) =>
              ServiceLocator.sl<MarketsBloc>()..add(const MarketsStarted()),
        ),
        BlocProvider<OrderBookBloc>(
          lazy: false,
          create: (_) => ServiceLocator.sl<OrderBookBloc>()
            ..add(const OrderBookPairSelected('BTC-USDT')),
        ),
        BlocProvider<WatchlistBloc>(
          lazy: false,
          create: (_) =>
              ServiceLocator.sl<WatchlistBloc>()..add(const WatchlistStarted()),
        ),
      ],
      child: MaterialApp.router(
        title: 'PulseTrade',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        routerConfig: router ?? AppRouter.router,
      ),
    );
  }
}
