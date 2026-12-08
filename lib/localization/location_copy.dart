import '../services/location_service.dart';

abstract final class LocationCopy {
  static const title = 'YOUR LOCATION';
  static const settings = 'OPEN SETTINGS';
  static const checkAgain = 'CHECK AGAIN';
  static const privacyTitle = 'Location & privacy';
  static const close = 'CLOSE';
  static const settingsUnavailable =
      'Open your device or browser settings to enable location, then try again.';
  static const privacy =
      'Immortal Snail uses your location while the app is open. Approximate location is accepted, but is less accurate.\n\nYour last location and pursuit state are saved on this device so the snail can continue when you return. We do not operate a game backend, keep your route history, or track you in the background. Offline movement uses your last saved location.\n\nOnline map requests send tile identifiers to OpenStreetMap. These identify the area you view, which may be precise at high zoom. The provider can also process your IP address. Google AdMob and UMP process advertising, device and network data under their own privacy terms. We do not attach raw GPS coordinates to ad requests.\n\nClear app data or uninstall to delete the local save. Revoking location access does not delete saved progress. Device backups may include app data on iOS. Read the complete PRIVACY POLICY for contact details, retention, deletion and third-party information. This version has no account or separate analytics SDK.';
  static String accuracy(double meters) =>
      'Reported accuracy: ±${meters.round()} m';
  static String action(LocationStatus status) => status == LocationStatus.idle
      ? 'USE MY LOCATION'
      : status == LocationStatus.ready
      ? 'REFRESH LOCATION'
      : 'TRY AGAIN';
  static String message(LocationStatus status) => switch (status) {
    LocationStatus.idle => 'Let the snail find your starting point. Location is used only while you have the app open.',
    LocationStatus.loading => 'Finding you…',
    LocationStatus.ready => 'Location acquired. Your starting point is ready.',
    LocationStatus.denied => 'Location permission is needed to establish your position. You can try again when ready.',
    LocationStatus.deniedForever =>
      'Location access is blocked. Enable it in app settings.',
    LocationStatus.disabled =>
      'Location services are off. Turn them on in device settings.',
    LocationStatus.timeout =>
      'Finding your location took too long. Try near a window or outdoors.',
    LocationStatus.unavailable =>
      'Location is unavailable. Check device settings and try again.',
  };
}
