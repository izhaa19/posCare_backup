class GenericResponse {
  final bool success;
  final String message;

  GenericResponse({required this.success, required this.message});

  factory GenericResponse.fromJson(Map<String, dynamic> json) {
    String msg = json['message']?.toString() ?? '';

    // Jika ada field 'errors' (validasi Laravel), ambil pesan pertama saja
    // agar tidak muncul "(and X more errors)"
    if (json['errors'] is Map) {
      final errors = json['errors'] as Map;
      if (errors.isNotEmpty) {
        final firstValue = errors.values.first;
        if (firstValue is List && firstValue.isNotEmpty) {
          msg = firstValue.first.toString();
        } else {
          msg = firstValue.toString();
        }
      }
    }

    return GenericResponse(
      success: json['success'] ?? false,
      message: msg,
    );
  }
}
