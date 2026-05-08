import 'KunjunganLansia.dart';

class KunjunganListResponse {
  final bool success;
  final String message;
  final List<KunjunganLansia> data;

  KunjunganListResponse({required this.success, required this.message, required this.data});

  factory KunjunganListResponse.fromJson(Map<String, dynamic> json) => KunjunganListResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: (json['data'] as List<dynamic>?)
                ?.map((e) => KunjunganLansia.fromJson(e))
                .toList() ??
            [],
      );
}
