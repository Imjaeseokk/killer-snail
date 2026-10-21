import '../utils/time_utils.dart';

abstract final class GameCopy {
  static const storageError =
      'Your saved pursuit could not be read or saved. It has not been reset. Check free storage and try again.';
  static const retry = 'RETRY SAVE';
  static const savedLocation =
      'Based on your last saved location. Refresh location when available.';
  static const clockBehind =
      'Your device clock is earlier than the last save. Movement will resume when time catches up.';
  static const arrival = 'THE SNAIL HAS REACHED YOUR LAST KNOWN LOCATION.';
  static const etaNote = 'Estimate assumes you stay here.';
  static String away(Duration elapsed, double meters) =>
      'You were away for ${TimeUtils.duration(elapsed)}.\nThe snail moved ${TimeUtils.distance(meters)}.';
}
