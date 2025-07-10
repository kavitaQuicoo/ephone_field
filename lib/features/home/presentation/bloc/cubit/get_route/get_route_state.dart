part of 'get_route_cubit.dart';

@freezed
class GetRouteState with _$GetRouteState {
  const factory GetRouteState.initial() = _Initial;
  const factory GetRouteState.loading() = _Loading;
  const factory GetRouteState.route(PolylineResult result) = _Route;
}
