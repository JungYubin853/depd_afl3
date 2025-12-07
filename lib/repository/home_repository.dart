import 'package:depd_mvvm_2025/data/network/network_api_service.dart';
import 'package:depd_mvvm_2025/model/model.dart';

/// Repository responsible for handling business logic related to shipping data.
class HomeRepository {
  // A single API service instance is enough for the entire app lifecycle.
  final NetworkApiServices _api = NetworkApiServices();

  /// Request international shipping cost calculation.
  Future<List<InternationalCost>> checkInternationalCost(
    String origin,
    String destination,    // Country ID
    int weight,
    String courier,
  ) async {
    final payload = {
      "origin": origin,
      "destination": destination,
      "weight": weight.toString(),
      "courier": courier,
      // "price": "lowest" // optional sorting parameter if needed
    };

    final response =
        await _api.postApiResponse('calculate/international-cost', payload);

    _validateResponse(response);

    final data = response['data'];
    if (data is! List) return [];

    return data.map((json) => InternationalCost.fromJson(json)).toList();
  }

  /// Fetch list of provinces.
  Future<List<Province>> fetchProvinceList() async {
    final response = await _api.getApiResponse('destination/province');

    _validateResponse(response);

    final data = response['data'];
    if (data is! List) return [];

    return data.map((json) => Province.fromJson(json)).toList();
  }

  /// Fetch list of cities based on a province ID.
  Future<List<City>> fetchCityList(dynamic provinceId) async {
    final response =
        await _api.getApiResponse('destination/city/$provinceId');

    _validateResponse(response);

    final data = response['data'];
    if (data is! List) return [];

    return data.map((json) => City.fromJson(json)).toList();
  }

  /// Calculate domestic shipping cost.
  Future<List<Costs>> checkShipmentCost(
    String origin,
    String originType,
    String destination,
    String destinationType,
    int weight,
    String courier,
  ) async {
    final payload = {
      "origin": origin,
      "destination": destination,
      "weight": weight.toString(),
      "courier": courier,
    };

    final response = await _api.postApiResponse(
      'calculate/district/domestic-cost',
      payload,
    );

    _validateResponse(response);

    final data = response['data'];
    if (data is! List) return [];

    return data.map((json) => Costs.fromJson(json)).toList();
  }

  /// Fetch list of countries for international shipping.
  Future<List<Country>> fetchCountryList({String? keyword}) async {
    String url = 'destination/international-destination?';

    // Append search parameter if keyword is provided
    if (keyword != null && keyword.isNotEmpty) {
      url += 'search=$keyword';
    }

    final response = await _api.getApiResponse(url);

    _validateResponse(
      response,
      defaultErrorMessage: 'Failed to load country list',
    );

    final data = response['data'];
    if (data is! List) return [];

    return data.map((json) => Country.fromJson(json)).toList();
  }

  /// Validates the API response meta block.
  void _validateResponse(Map<String, dynamic> response,
      {String defaultErrorMessage = 'Unknown API error'}) {
    final meta = response['meta'];

    if (meta == null || meta['status'] != 'success') {
      throw Exception(meta?['message'] ?? defaultErrorMessage);
    }
  }
}
