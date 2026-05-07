class GenericCountResponse {
  final bool success;
  final String message;
  final int totalVaccines;

  GenericCountResponse({required this.success, required this.message, required this.totalVaccines});

  factory GenericCountResponse.fromJson(Map<String, dynamic> json) =>
      GenericCountResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        totalVaccines: json['total_vaccines'] ?? 0,
      );
}
