import 'UserModel.dart';

/// Response dari Laravel AuthApiController@login
/// Format: { "success": true, "message": "...", "data": { "token": "...", "user": {...} } }
class UserResponse {
  final bool success;
  final String message;
  final String? token;
  final UserModel? user;

  UserResponse({
    required this.success,
    required this.message,
    this.token,
    this.user,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    // Data bisa ada di root atau di dalam 'data'
    final data = json['data'] as Map<String, dynamic>?;

    return UserResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      // Token bisa di root atau di dalam data
      token: json['token'] ?? data?['token'],
      // User bisa di root atau di dalam data
      user: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : data?['user'] != null
              ? UserModel.fromJson(data!['user'])
              : null,
    );
  }
}
