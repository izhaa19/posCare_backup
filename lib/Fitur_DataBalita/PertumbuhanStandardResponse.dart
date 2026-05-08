import 'PertumbuhanStandardData.dart';

class PertumbuhanStandardResponse {
  final bool success;
  final String message;
  final List<PertumbuhanStandardData> data;

  PertumbuhanStandardResponse({required this.success, required this.message, required this.data});

  factory PertumbuhanStandardResponse.fromJson(Map<String, dynamic> json) =>
      PertumbuhanStandardResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: (json['data'] as List<dynamic>?)
                ?.map((e) => PertumbuhanStandardData.fromJson(e))
                .toList() ??
            [],
      );
}
