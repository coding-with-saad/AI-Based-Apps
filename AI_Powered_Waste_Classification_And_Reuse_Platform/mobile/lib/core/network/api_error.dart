class ApiError implements Exception {
  final String code;
  final String message;
  final dynamic details;
  final int statusCode;

  ApiError({
    required this.code,
    required this.message,
    this.details,
    this.statusCode = 400,
  });

  factory ApiError.fromJson(Map<String, dynamic> json, int statusCode) {
    if (json.containsKey('error') && json['error'] is Map) {
      final err = json['error'] as Map<String, dynamic>;
      return ApiError(
        code: err['code']?.toString() ?? 'UNKNOWN_ERROR',
        message: err['message']?.toString() ?? 'An unexpected error occurred',
        details: err['details'],
        statusCode: statusCode,
      );
    }
    return ApiError(
      code: 'SERVER_ERROR',
      message:
          json['message']?.toString() ?? 'Server returned invalid error format',
      statusCode: statusCode,
    );
  }

  @override
  String toString() =>
      'ApiError(code: $code, message: $message, status: $statusCode)';
}
