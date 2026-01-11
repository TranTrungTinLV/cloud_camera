import 'package:camera_app/src/features/user_profile/user_profile.dart';

class SetUserLocation {
  final UserProfileRepository repository;

  SetUserLocation(this.repository);

  Future<void> call(String lat, String lon) async {
    return await repository.setUserLocation(lat, lon);
  }
}
