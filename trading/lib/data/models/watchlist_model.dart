import 'dart:convert';
import '../../domain/entities/watchlist.dart';

class WatchlistModel extends Watchlist {
  const WatchlistModel({
    required super.id,
    required super.name,
    required super.symbols,
  });

  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    return WatchlistModel(
      id: json['id'] as String,
      name: json['name'] as String,
      symbols: List<String>.from(json['symbols'] as List),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'symbols': symbols,
      };

  factory WatchlistModel.fromEntity(Watchlist w) => WatchlistModel(
        id: w.id,
        name: w.name,
        symbols: List<String>.from(w.symbols),
      );

  static List<WatchlistModel> listFromJsonString(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list.map((e) => WatchlistModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static String listToJsonString(List<Watchlist> watchlists) {
    final list = watchlists.map((w) => WatchlistModel.fromEntity(w).toJson()).toList();
    return jsonEncode(list);
  }
}
