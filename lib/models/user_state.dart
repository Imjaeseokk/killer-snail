import 'geo_point.dart';

class UserState {
  const UserState({required this.lastPosition});
  final GeoPoint lastPosition;
  Map<String, dynamic> toJson() => lastPosition.toJson();
  factory UserState.fromJson(Map<String, dynamic> json) =>
      UserState(lastPosition: GeoPoint.fromJson(json));
}
