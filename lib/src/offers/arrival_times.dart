import 'package:shared/shared.dart';

const _step = Duration(minutes: 15);

/// The times left in the customer's window, with [proposed] when it is one of
/// them. The end of the window is not, as the database refuses it.
List<DateTime> arrivalTimes(
  ServiceRequest request,
  DateTime now, {
  DateTime? proposed,
}) {
  final ServiceRequest(:windowStart, :windowEnd) = request;
  return {
    for (
      var time = windowStart;
      time.isBefore(windowEnd);
      time = time.add(_step)
    )
      time,
    if (proposed != null &&
        !proposed.isBefore(windowStart) &&
        proposed.isBefore(windowEnd))
      proposed,
  }.where((time) => time.isAfter(now)).toList()..sort();
}
