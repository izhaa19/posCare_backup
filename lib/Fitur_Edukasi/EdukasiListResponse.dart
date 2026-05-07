import 'EdukasiModel.dart';

class EdukasiListResponse {
  final bool success;
  final String message;
  final List<EdukasiModel> articles;

  EdukasiListResponse({required this.success, required this.message, required this.articles});

  factory EdukasiListResponse.fromJson(Map<String, dynamic> json) =>
      EdukasiListResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        articles: (json['data'] as List<dynamic>?)
                ?.map((e) => EdukasiModel.fromJson(e))
                .toList() ??
            [],
      );
}
