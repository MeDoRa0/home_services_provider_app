import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

/// The current time, which tests replace.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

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
