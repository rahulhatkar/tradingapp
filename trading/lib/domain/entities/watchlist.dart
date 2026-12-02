import 'package:equatable/equatable.dart';

/// A named user-created watchlist containing an ordered list of stock symbols.
class Watchlist extends Equatable {
  /// Unique identifier for this watchlist (UUID v4).
  final String id;

  /// Display name chosen by the user.
  final String name;

  /// Ordered list of stock symbols tracked in this watchlist.
  final List<String> symbols;

  const Watchlist({
    required this.id,
    required this.name,
    required this.symbols,
  });

  /// Returns a copy with the given fields replaced.
  Watchlist copyWith({
    String? id,
    String? name,
    List<String>? symbols,
  }) {
    return Watchlist(
      id: id ?? this.id,
      name: name ?? this.name,
      symbols: symbols ?? this.symbols,
    );
  }

  @override
  List<Object?> get props => [id, name, symbols];
}
