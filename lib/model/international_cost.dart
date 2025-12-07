part of 'model.dart';

class InternationalCost {
  final String? name;
  final String? code;
  final String? service;
  final String? description;
  final String? currency;
  final int? cost;
  final String? etd;
  final String? currencyUpdatedAt;
  final double? currencyValue;

  const InternationalCost({
    this.name,
    this.code,
    this.service,
    this.description,
    this.currency,
    this.cost,
    this.etd,
    this.currencyUpdatedAt,
    this.currencyValue,
  });

  /// Creates an instance from JSON data.
  /// Some fields may come as numeric or string, so we safely convert them.
  factory InternationalCost.fromJson(Map<String, dynamic> json) {
    return InternationalCost(
      name: json['name'],
      code: json['code'],
      service: json['service'],
      description: json['description'],
      currency: json['currency'],
      cost: (json['cost'] as num?)?.toInt(),
      etd: json['etd'],
      currencyUpdatedAt: json['currency_updated_at'],
      currencyValue: (json['currency_value'] as num?)?.toDouble(),
    );
  }

  /// Converts the model back into JSON format.
  Map<String, dynamic> toJson() => {
        'name': name,
        'code': code,
        'service': service,
        'description': description,
        'currency': currency,
        'cost': cost,
        'etd': etd,
        'currency_updated_at': currencyUpdatedAt,
        'currency_value': currencyValue,
      };
}
