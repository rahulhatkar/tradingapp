import 'dart:convert';

import '../../domain/entities/holding.dart';

/// Data-layer model that adds JSON serialisation to [Holding].
class HoldingModel extends Holding {
  const HoldingModel({
    required super.symbol,
    required super.quantity,
    required super.avgCost,
  });

  /// Deserialises a [HoldingModel] from a JSON map.
  factory HoldingModel.fromJson(Map<String, dynamic> json) {
    return HoldingModel(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      avgCost: (json['avgCost'] as num).toDouble(),
    );
  }

  /// Serialises this model to a JSON map.
  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'avgCost': avgCost,
      };

  /// Creates a [HoldingModel] from a domain [Holding] entity.
  factory HoldingModel.fromEntity(Holding h) => HoldingModel(
        symbol: h.symbol,
        quantity: h.quantity,
        avgCost: h.avgCost,
      );

  /// Deserialises a JSON string into a list of [HoldingModel] instances.
  static List<HoldingModel> listFromJsonString(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list
        .map((e) => HoldingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Serialises a list of [Holding] entities to a JSON string.
  static String listToJsonString(List<Holding> holdings) {
    final list =
        holdings.map((h) => HoldingModel.fromEntity(h).toJson()).toList();
    return jsonEncode(list);
  }
}
