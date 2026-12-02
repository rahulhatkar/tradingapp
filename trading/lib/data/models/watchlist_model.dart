import 'dart:convert';

import '../../domain/entities/watchlist.dart';

/// Data-layer model that adds JSON serialisation to [Watchlist].
class WatchlistModel extends Watchlist {
  const WatchlistModel({
    required super.id,
    required super.name,
    required super.symbols,
  });

  /// Deserialises a [WatchlistModel] from a JSON map.
  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    return WatchlistModel(
      id: json['id'] as String,
      name: json['name'] as String,
      symbols: List<String>.from(json['symbols'] as List),
    );
  }

  /// Serialises this model to a JSON map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'symbols': symbols,
      };

  /// Creates a [WatchlistModel] from a domain [Watchlist] entity.
  factory WatchlistModel.fromEntity(Watchlist w) => WatchlistModel(
        id: w.id,
        name: w.name,
        symbols: List<String>.from(w.symbols),
      );

  /// Deserialises a JSON string into a list of [WatchlistModel] instances.
  static List<WatchlistModel> listFromJsonString(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list
        .map((e) => WatchlistModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Serialises a list of [Watchlist] entities to a JSON string.
  static String listToJsonString(List<Watchlist> watchlists) {
    final list =
        watchlists.map((w) => WatchlistModel.fromEntity(w).toJson()).toList();
    return jsonEncode(list);
  }
}
