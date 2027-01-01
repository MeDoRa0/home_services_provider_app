import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current time, which tests replace.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
