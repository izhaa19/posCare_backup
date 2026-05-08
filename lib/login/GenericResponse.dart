class GenericResponse {
  final bool success;
  final String message;

  GenericResponse({required this.success, required this.message});

  factory GenericResponse.fromJson(Map<String, dynamic> json) => GenericResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
      );
}
