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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF1A1A1A),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  final prefs = await SharedPreferences.getInstance();
  final feed = MockMarketFeed(prefs);
  final portfolioRepo = PortfolioRepositoryImpl(prefs);
  final watchlistRepo = WatchlistRepositoryImpl(prefs);

  runApp(TradingApp(
    feed: feed,
    portfolioRepo: portfolioRepo,
    watchlistRepo: watchlistRepo,
  ));
}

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
        BlocProvider<MarketBloc>(
          create: (_) => MarketBloc(feed)..add(const MarketStarted()),
        ),
        BlocProvider<WatchlistBloc>(
          create: (_) =>
              WatchlistBloc(watchlistRepo)..add(const WatchlistLoadRequested()),
        ),
        BlocProvider<WalletBloc>(
          create: (_) =>
              WalletBloc(portfolioRepo)..add(const WalletLoadRequested()),
        ),
        BlocProvider<HoldingsBloc>(
          create: (context) {
            final bloc = HoldingsBloc(portfolioRepo)
              ..add(const HoldingsLoadRequested());
            return bloc;
          },
        ),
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
