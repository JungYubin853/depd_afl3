part of 'model.dart';

class Country {
  final String? id;
  final String? name;

  Country({this.id, this.name});

  factory Country.fromJson(Map<String, dynamic> json) {
    // Some APIs (e.g., RajaOngkir) may return the country ID using different keys.
    // We safely check for all possible variations to avoid null results.
    return Country(
      id: json['country_id'] ?? json['id'],
      name: json['country_name'] ?? json['name'],
    );
  }
}
