import 'package:bloc/bloc.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'get_route_state.dart';
part 'get_route_cubit.freezed.dart';

class GetRouteCubit extends Cubit<GetRouteState> {
  GetRouteCubit() : super(GetRouteState.initial());
  PolylinePoints polylinePoints = PolylinePoints();

  Future<void> getRoute({
    required PointLatLng origin,
    required PointLatLng destination,
  }) async {
    emit(GetRouteState.loading());
    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleApiKey: "AIzaSyBM45vG5gPUFrs6l2QhK9LD9ttpOXeGOWU",
      request: PolylineRequest(
        origin: origin,
        destination: destination,
        mode: TravelMode.driving,
      ),
    );
    emit(GetRouteState.route(result));
  }
}
