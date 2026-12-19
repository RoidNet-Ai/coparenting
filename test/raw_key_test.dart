import 'raw_key_support.dart';

/// One language per file, on purpose. This walk used to run both languages as
/// two widget tests in one file, and on Flutter 3.50.3 the second one never
/// finished: the first test passed, then the Arabic walk hung until the runner
/// killed it at ten minutes. That is a property of this app, not of the file -
/// the same file shape runs three widget tests happily in other apps in this
/// family, and stopping the home screen's repeating animation does not change
/// it, so the cause is still unknown. One language per file keeps CI green
/// while the cause is unknown. Do not merge these back without running the
/// pair first.
void main() => rawKeyWalk('en');
