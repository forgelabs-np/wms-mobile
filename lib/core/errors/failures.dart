import 'exceptions.dart';

/// Converts any thrown error into a message that is safe to show in the UI.
///
/// [AppException]s already carry a user-facing message; everything else
/// (bugs, unexpected shapes) falls back to a generic message so the UI never
/// leaks raw exception details.
String failureMessage(Object error) {
  if (error is AppException) return error.message;
  return 'Something went wrong. Please try again.';
}
