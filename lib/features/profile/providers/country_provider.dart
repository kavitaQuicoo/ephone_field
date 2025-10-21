import 'package:ephone_field/ephone_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:quicoo_driver_app/service/remote_data/utility_api.dart';
import 'package:quicoo_driver_app/models/country_data_model.dart';

// Provider for IFetchCountryApi implementation (inject your real API)
final fetchCountryApiProvider = Provider<IFetchCountryApi>((ref) {
  return FetchCountryApi(); // ✅ Correct
});


// StateNotifier for CountryAppState
class CountryNotifier extends StateNotifier<ApiResponse<CountryDataModel>?> {
  final IFetchCountryApi api;

  CountryNotifier(this.api) : super(null) {
    fetchCountries();
  }

  Future<void> fetchCountries() async {
    final result = await api.fetchCountries();
    if (result.isSuccess) {
      state = result;
    } else {
      state = ApiResponse.failure(msg: result.message);
    }
  }
}

// Provider with API response
// countryProvider fetches API data
final countryProvider = StateNotifierProvider<CountryNotifier, ApiResponse<CountryDataModel>?>((ref) {
  final api = ref.watch(fetchCountryApiProvider);
  return CountryNotifier(api);
});

// selectedCountryProvider holds a CountryModel from API
final selectedCountryProvider = StateProvider<CountryModel?>((ref) {
  final countryState = ref.watch(countryProvider);

  if (countryState?.isSuccess ?? false) {
    final countries = countryState!.data!.countries;

    // Pick AU first if present, else first country
    final au = countries.firstWhere(
      (c) => c.countryCode == "AU",
      orElse: () => countries.first,
    );

    return au;
  }
  return null;
});

