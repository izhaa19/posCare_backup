import 'PengukuranHistory.dart';

class PengukuranHistoryResponse {
  final bool success;
  final String message;
  final List<PengukuranHistory> data;

  PengukuranHistoryResponse({required this.success, required this.message, required this.data});

  factory PengukuranHistoryResponse.fromJson(Map<String, dynamic> json) =>
      PengukuranHistoryResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: (json['data'] as List<dynamic>?)
                ?.map((e) => PengukuranHistory.fromJson(e))
                .toList() ??
            [],
      );
}
