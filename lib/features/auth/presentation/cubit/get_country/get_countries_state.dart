part of 'get_countries_cubit.dart';

@freezed
class GetCountriesState with _$GetCountriesState {
  const factory GetCountriesState.initial() = _Initial;
  const factory GetCountriesState.loading() = _Loading;
  const factory GetCountriesState.countriesLoaded({
    required List<CountryAPI> countries,
  }) = _CountriesLoaded;
  const factory GetCountriesState.error() = _Error;
}
