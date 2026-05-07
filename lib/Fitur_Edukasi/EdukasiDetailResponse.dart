import 'EdukasiDetailModel.dart';

class EdukasiDetailResponse {
  final bool success;
  final String message;
  final EdukasiDetailModel? article;

  EdukasiDetailResponse({required this.success, required this.message, this.article});

  factory EdukasiDetailResponse.fromJson(Map<String, dynamic> json) =>
      EdukasiDetailResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        article: json['data'] != null
            ? EdukasiDetailModel.fromJson(json['data'])
            : null,
      );
}
