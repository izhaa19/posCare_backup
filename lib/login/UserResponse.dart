import 'UserModel.dart';

class UserResponse {
  final bool success;
  final String message;
  final UserModel? user;

  UserResponse({
    required this.success,
    required this.message,
    this.user,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) => UserResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      );
}
