class AppException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;

  AppException(this.message, {this.statusCode, this.details});

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException([super.message = 'Gagal terhubung ke server. Periksa koneksi internet Anda.']);
}

class TimeoutException extends AppException {
  TimeoutException([super.message = 'Waktu permintaan habis. Silakan coba beberapa saat lagi.']);
}

class AuthException extends AppException {
  AuthException([super.message = 'Sesi Anda telah berakhir. Silakan login kembali.', int? statusCode = 401])
      : super(statusCode: statusCode);
}

class ApiException extends AppException {
  ApiException(super.message, {super.statusCode, super.details});
}

class GpsException extends AppException {
  GpsException(super.message);
}
