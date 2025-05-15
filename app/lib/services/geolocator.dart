import 'package:geolocator/geolocator.dart';
import 'notifications.dart';

Future<void> checkSpeed() async {
  bool serviceEnabled;
  LocationPermission permission;

  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    // Handle location services disabled
    return;
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission != LocationPermission.whileInUse && permission != LocationPermission.always) {
      // Handle permission denied
      return;
    }
  }

  Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Minimum distance in meters between updates
    ),
  ).listen((Position position) {
    double speed = position.speed;  // Speed in m/s
    if (speed > 20 / 3.6) {  // 20 km/h converted to m/s
      // Trigger notification here
      sendNotification();
    }
  });
}
