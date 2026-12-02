import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../holdings/holdings_page.dart';
import '../home/home_page.dart';
import '../market/market_page.dart';
import '../profile/profile_page.dart';
import '../watchlist/watchlist_page.dart';

/// Root scaffold that hosts all five main tabs via an [IndexedStack].
///
/// An [IndexedStack] preserves each tab's scroll position and bloc state
/// when the user switches tabs — pages are built once and kept alive.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  /// Index of the currently visible tab.
  int _selectedIndex = 0;

  /// All five tab pages, instantiated once and kept alive by [IndexedStack].
  static const _pages = [
    HomePage(),
    MarketPage(),
    WatchlistPage(),
    HoldingsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Wallet balance bar shown above the tab bar on all screens.
          _WalletBar(),
          BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (i) => setState(() => _selectedIndex = i),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.show_chart),
                label: 'Market',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bookmark_border),
                activeIcon: Icon(Icons.bookmark),
                label: 'Watchlist',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_balance_wallet_outlined),
                activeIcon: Icon(Icons.account_balance_wallet),
                label: 'Holdings',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Thin bar above the bottom nav bar showing the live available wallet balance
/// and a feed-alive indicator dot.
class _WalletBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WalletBloc, WalletState>(
      builder: (context, state) {
        if (state is! WalletLoaded) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(color: AppColors.border, width: 0.5),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.wallet, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              const Text(
                'Balance:',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 11),
              ),
              const SizedBox(width: 4),
              Text(
                formatAmount(state.balance),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const Spacer(),
              const Text(
                'Mock Feed',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 10),
              ),
              const SizedBox(width: 6),
              // Green dot indicating the feed is live.
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.gain,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
