import 'ChildModel.dart';

class ChildListResponse {
  final bool success;
  final String message;
  final List<ChildModel> data;

  ChildListResponse({required this.success, required this.message, required this.data});

  factory ChildListResponse.fromJson(Map<String, dynamic> json) => ChildListResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: (json['data'] as List<dynamic>?)
                ?.map((e) => ChildModel.fromJson(e))
                .toList() ??
            [],
      );
}
