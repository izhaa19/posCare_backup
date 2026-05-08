import 'NextVaccine.dart';

/// VaccineResponse — response dari endpoint poscare_get_next_vaccine_mobile.php
/// Di native ini file terpisah dari NextVaccine.java
class VaccineResponse {
  final bool success;
  final String message;
  final NextVaccine? nextVaccine;

  VaccineResponse({
    required this.success,
    required this.message,
    this.nextVaccine,
  });

  factory VaccineResponse.fromJson(Map<String, dynamic> json) => VaccineResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        nextVaccine: json['nextVaccine'] != null
            ? NextVaccine.fromJson(json['nextVaccine'])
            : null,
      );
}
