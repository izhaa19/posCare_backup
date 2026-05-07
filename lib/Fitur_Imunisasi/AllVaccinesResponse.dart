import 'VaccineItem.dart';

class AllVaccinesResponse {
  final bool success;
  final String message;
  final List<VaccineItem> data;

  AllVaccinesResponse({required this.success, required this.message, required this.data});

  factory AllVaccinesResponse.fromJson(Map<String, dynamic> json) =>
      AllVaccinesResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: (json['data'] as List<dynamic>?)
                ?.map((e) => VaccineItem.fromJson(e))
                .toList() ??
            [],
      );
}
