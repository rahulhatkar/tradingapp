import 'dart:convert';
import '../../domain/entities/holding.dart';

class HoldingModel extends Holding {
  const HoldingModel({
    required super.symbol,
    required super.quantity,
    required super.avgCost,
  });

  factory HoldingModel.fromJson(Map<String, dynamic> json) {
    return HoldingModel(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      avgCost: (json['avgCost'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'avgCost': avgCost,
      };

  factory HoldingModel.fromEntity(Holding h) => HoldingModel(
        symbol: h.symbol,
        quantity: h.quantity,
        avgCost: h.avgCost,
      );

  static List<HoldingModel> listFromJsonString(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list.map((e) => HoldingModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static String listToJsonString(List<Holding> holdings) {
    final list = holdings.map((h) => HoldingModel.fromEntity(h).toJson()).toList();
    return jsonEncode(list);
  }
}
