import 'package:flutter/material.dart';

import 'package:depd_mvvm_2025/model/model.dart';
import 'package:depd_mvvm_2025/data/response/status.dart';
import 'package:depd_mvvm_2025/data/response/api_response.dart';
import 'package:depd_mvvm_2025/repository/home_repository.dart';

/// ViewModel responsible for managing state related to:
/// - Provinces
/// - Cities (origin & destination)
/// - Domestic shipping cost
/// - International shipping cost
/// - Country list (international search)
class HomeViewModel with ChangeNotifier {
  final HomeRepository _repo = HomeRepository();

  /// ---------------------------------------------------------------------------
  /// PROVINCES
  /// ---------------------------------------------------------------------------
  ApiResponse<List<Province>> provinceList = ApiResponse.notStarted();

  void _setProvinceList(ApiResponse<List<Province>> response) {
    provinceList = response;
    notifyListeners();
  }

  /// Loads the list of provinces from API.
  Future<void> loadProvinceList() async {
    if (provinceList.status == Status.completed) return;

    _setProvinceList(ApiResponse.loading());

    _repo.fetchProvinceList().then(
      (value) => _setProvinceList(ApiResponse.completed(value)),
      onError: (error, _) =>
          _setProvinceList(ApiResponse.error(error.toString())),
    );
  }

  /// ---------------------------------------------------------------------------
  /// CITY CACHE (used for both origin and destination)
  /// ---------------------------------------------------------------------------
  final Map<int, List<City>> _cityCache = {};

  /// ---------------------------------------------------------------------------
  /// ORIGIN CITIES
  /// ---------------------------------------------------------------------------
  ApiResponse<List<City>> originCityList = ApiResponse.notStarted();

  void _setOriginCityList(ApiResponse<List<City>> response) {
    originCityList = response;
    notifyListeners();
  }

  Future<void> loadOriginCities(int provinceId) async {
    if (_cityCache.containsKey(provinceId)) {
      _setOriginCityList(ApiResponse.completed(_cityCache[provinceId]!));
      return;
    }

    _setOriginCityList(ApiResponse.loading());

    _repo.fetchCityList(provinceId).then(
      (value) {
        _cityCache[provinceId] = value;
        _setOriginCityList(ApiResponse.completed(value));
      },
      onError: (error, _) =>
          _setOriginCityList(ApiResponse.error(error.toString())),
    );
  }

  /// ---------------------------------------------------------------------------
  /// DESTINATION CITIES
  /// ---------------------------------------------------------------------------
  ApiResponse<List<City>> destinationCityList = ApiResponse.notStarted();

  void _setDestinationCityList(ApiResponse<List<City>> response) {
    destinationCityList = response;
    notifyListeners();
  }

  Future<void> loadDestinationCities(int provinceId) async {
    if (_cityCache.containsKey(provinceId)) {
      _setDestinationCityList(ApiResponse.completed(_cityCache[provinceId]!));
      return;
    }

    _setDestinationCityList(ApiResponse.loading());

    _repo.fetchCityList(provinceId).then(
      (value) {
        _cityCache[provinceId] = value;
        _setDestinationCityList(ApiResponse.completed(value));
      },
      onError: (error, _) =>
          _setDestinationCityList(ApiResponse.error(error.toString())),
    );
  }

  /// ---------------------------------------------------------------------------
  /// DOMESTIC SHIPPING COST
  /// ---------------------------------------------------------------------------
  ApiResponse<List<Costs>> domesticCostList = ApiResponse.notStarted();

  void _setDomesticCost(ApiResponse<List<Costs>> response) {
    domesticCostList = response;
    notifyListeners();
  }

  bool isLoading = false;
  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> checkDomesticCost(
    String origin,
    String originType,
    String destination,
    String destinationType,
    int weight,
    String courier,
  ) async {
    _setLoading(true);
    _setDomesticCost(ApiResponse.loading());

    _repo
        .checkShipmentCost(
          origin,
          originType,
          destination,
          destinationType,
          weight,
          courier,
        )
        .then(
      (value) {
        _setDomesticCost(ApiResponse.completed(value));
        _setLoading(false);
      },
      onError: (error, _) {
        _setDomesticCost(ApiResponse.error(error.toString()));
        _setLoading(false);
      },
    );
  }

  /// ---------------------------------------------------------------------------
  /// INTERNATIONAL SHIPPING COST
  /// ---------------------------------------------------------------------------
  ApiResponse<List<InternationalCost>> _internationalCostList =
      ApiResponse.notStarted();

  ApiResponse<List<InternationalCost>> get internationalCostList =>
      _internationalCostList;

  Future<void> checkInternationalCost(
    String originId,
    String destinationId,
    int weight,
    String courier,
  ) async {
    _internationalCostList = ApiResponse.loading();
    isLoading = true;
    notifyListeners();

    try {
      final result = await _repo.checkInternationalCost(
        originId,
        destinationId,
        weight,
        courier,
      );

      _internationalCostList = ApiResponse.completed(result);
    } catch (e) {
      _internationalCostList = ApiResponse.error(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// ---------------------------------------------------------------------------
  /// INTERNATIONAL COUNTRY SEARCH
  /// ---------------------------------------------------------------------------
  ApiResponse<List<Country>> _countryList = ApiResponse.notStarted();
  ApiResponse<List<Country>> get countryList => _countryList;

  Future<void> searchCountries({String? query}) async {
    _countryList = ApiResponse.loading();
    notifyListeners();

    try {
      final result = await _repo.fetchCountryList(keyword: query);
      _countryList = ApiResponse.completed(result);
    } catch (e) {
      _countryList = ApiResponse.error(e.toString());
    }

    notifyListeners();
  }
}
