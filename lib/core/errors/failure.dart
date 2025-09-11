/// Represents a domain-level failure with human-friendly [message]
/// and optional machine-friendly [code].
class Failure {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() =>
      'Failure(message: ' + message + ', code: ' + (code ?? 'null') + ')';
}
