import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:geolocator/geolocator.dart';

part 'geoloc_state.dart';
part 'geoloc_cubit.freezed.dart';

class GeolocCubit extends Cubit<GeolocState> {
  GeolocCubit() : super(GeolocState.initial());

  void startLocation() {
    emit(GeolocState.loading());

    Geolocator.getCurrentPosition().then((value) {
      emit(GeolocState.locationLoaded(position: value));
    });
  }

  Future<void> getPermissions() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    permission = await Geolocator.checkPermission();
    if (!serviceEnabled) {
      emit(GeolocState.error());
    } else if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        emit(GeolocState.error());
      } else {
        final position = await Geolocator.getCurrentPosition();
        emit(GeolocState.locationLoaded(position: position));
      }
    } else if (permission == LocationPermission.deniedForever) {
      emit(GeolocState.error());
    } else {
      final position = await Geolocator.getCurrentPosition();
      emit(GeolocState.locationLoaded(position: position));
    }
  }

  Future<void> getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition();
    emit(GeolocState.locationLoaded(position: position));
  }

  void startLocationStream() {
    Geolocator.getPositionStream().listen((position) {
      emit(GeolocState.locationLoaded(position: position));
    });
  }
}
