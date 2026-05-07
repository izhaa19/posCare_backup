import 'ChildModel.dart';

class ChildDetailResponse {
  final bool success;
  final String message;
  final ChildModel? data;

  ChildDetailResponse({required this.success, required this.message, this.data});

  factory ChildDetailResponse.fromJson(Map<String, dynamic> json) => ChildDetailResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: json['data'] != null ? ChildModel.fromJson(json['data']) : null,
      );
}
