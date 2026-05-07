import 'LansiaModel.dart';

class LansiaListResponse {
  final bool success;
  final String message;
  final List<LansiaModel> data;

  LansiaListResponse({required this.success, required this.message, required this.data});

  factory LansiaListResponse.fromJson(Map<String, dynamic> json) => LansiaListResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: (json['data'] as List<dynamic>?)
                ?.map((e) => LansiaModel.fromJson(e))
                .toList() ??
            [],
      );
}
