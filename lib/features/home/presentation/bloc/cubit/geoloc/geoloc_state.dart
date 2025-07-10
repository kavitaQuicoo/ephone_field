part of 'geoloc_cubit.dart';

@freezed
class GeolocState with _$GeolocState {
  const factory GeolocState.initial() = _Initial;
  const factory GeolocState.loading() = _Loading;
  const factory GeolocState.locationLoaded({required Position position}) =
      LocationLoaded;
  const factory GeolocState.error() = _Error;
}
