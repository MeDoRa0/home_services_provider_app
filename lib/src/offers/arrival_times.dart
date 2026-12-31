import 'package:shared/shared.dart';

const _step = Duration(minutes: 15);

/// The times left in the customer's window. Its end is not one of them, as the
/// database refuses it.
List<DateTime> arrivalTimes(ServiceRequest request, DateTime now) => [
  for (
    var time = request.windowStart;
    time.isBefore(request.windowEnd);
    time = time.add(_step)
  )
    if (time.isAfter(now)) time,
];
