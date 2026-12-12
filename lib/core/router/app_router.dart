import 'package:go_router/go_router.dart';
import 'package:pulsetrade/core/router/app_shell.dart';
import 'package:pulsetrade/features/markets/presentation/pages/markets_page.dart';
import 'package:pulsetrade/features/order_book/presentation/pages/trade_page.dart';
import 'package:pulsetrade/features/watchlist/presentation/pages/watchlist_page.dart';

/// Application route definitions powered by [GoRouter].
abstract final class AppRouter {
  static const String marketsPath = '/markets';
  static const String tradePath = '/trade';
  static const String watchlistPath = '/watchlist';

  static final GoRouter router = createRouter();

  static GoRouter createRouter({String initialLocation = marketsPath}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return AppShell(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: marketsPath,
                  name: 'markets',
                  builder: (context, state) => const MarketsPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: tradePath,
                  name: 'trade',
                  builder: (context, state) {
                    final pair = state.uri.queryParameters['pair'];
                    return TradePage(pairSymbol: pair);
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: watchlistPath,
                  name: 'watchlist',
                  builder: (context, state) => const WatchlistPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
