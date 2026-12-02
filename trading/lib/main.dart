import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/mock_market_feed.dart';
import 'data/repositories/portfolio_repository_impl.dart';
import 'data/repositories/watchlist_repository_impl.dart';
import 'presentation/blocs/holdings/holdings_bloc.dart';
import 'presentation/blocs/market/market_bloc.dart';
import 'presentation/blocs/order/order_bloc.dart';
import 'presentation/blocs/wallet/wallet_bloc.dart';
import 'presentation/blocs/watchlist/watchlist_bloc.dart';
import 'presentation/pages/shell/app_shell.dart';

/// Entry point: initialises SharedPreferences and all repository/feed
/// instances before mounting the widget tree.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Dark status bar and navigation bar to match the app theme.
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF1A1A1A),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Single SharedPreferences instance shared by all repositories.
  final prefs = await SharedPreferences.getInstance();

  // MockMarketFeed reads the persisted tick rate from prefs on construction.
  final feed = MockMarketFeed(prefs);

  final portfolioRepo = PortfolioRepositoryImpl(prefs);
  final watchlistRepo = WatchlistRepositoryImpl(prefs);

  runApp(TradingApp(
    feed: feed,
    portfolioRepo: portfolioRepo,
    watchlistRepo: watchlistRepo,
  ));
}

/// Root widget that wires up all BLoC providers and applies the app theme.
///
/// All blocs are provided at the root so every screen can read them without
/// needing to pass instances down the widget tree.
class TradingApp extends StatelessWidget {
  final MockMarketFeed feed;
  final PortfolioRepositoryImpl portfolioRepo;
  final WatchlistRepositoryImpl watchlistRepo;

  const TradingApp({
    super.key,
    required this.feed,
    required this.portfolioRepo,
    required this.watchlistRepo,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // MarketBloc starts the feed immediately so prices are live from launch.
        BlocProvider<MarketBloc>(
          create: (_) => MarketBloc(feed)..add(const MarketStarted()),
        ),
        // WatchlistBloc loads persisted watchlists on startup.
        BlocProvider<WatchlistBloc>(
          create: (_) =>
              WatchlistBloc(watchlistRepo)..add(const WatchlistLoadRequested()),
        ),
        // WalletBloc loads the persisted balance on startup.
        BlocProvider<WalletBloc>(
          create: (_) =>
              WalletBloc(portfolioRepo)..add(const WalletLoadRequested()),
        ),
        // HoldingsBloc loads persisted holdings on startup.
        BlocProvider<HoldingsBloc>(
          create: (_) =>
              HoldingsBloc(portfolioRepo)..add(const HoldingsLoadRequested()),
        ),
        // OrderBloc starts idle; the form is opened on demand.
        BlocProvider<OrderBloc>(
          create: (_) => OrderBloc(portfolioRepo),
        ),
      ],
      child: MaterialApp(
        title: 'Trading App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const AppShell(),
      ),
    );
  }
}
