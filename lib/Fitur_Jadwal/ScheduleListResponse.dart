import 'ScheduleModel.dart';

class ScheduleListResponse {
  final bool success;
  final String message;
  final List<ScheduleModel> schedules;

  ScheduleListResponse({required this.success, required this.message, required this.schedules});

  factory ScheduleListResponse.fromJson(Map<String, dynamic> json) =>
      ScheduleListResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        schedules: (json['data'] as List<dynamic>?)
                ?.map((e) => ScheduleModel.fromJson(e))
                .toList() ??
            [],
      );
}
