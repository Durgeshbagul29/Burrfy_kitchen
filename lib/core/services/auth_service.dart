import '../../features/authentication/models/auth_models.dart';
import '../../features/authentication/models/kitchen_me_model.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../network/api_response.dart';

/// Handles all authentication and account-session API requests via [ApiClient].
class AuthService {
  const AuthService(this._client);

  final ApiClient _client;

  Future<ApiResponse<LoginResponse>> login(LoginRequest request) {
    return _client.post<LoginResponse>(
      ApiEndpoints.login,
      data: request.toJson(),
      requiresAuth: false,
      parser: LoginResponse.fromJson,
    );
  }

  Future<ApiResponse<KitchenMeResponse>> getMe() {
    return _client.get<KitchenMeResponse>(
      ApiEndpoints.me,
      parser: KitchenMeResponse.fromJson,
    );
  }

  Future<ApiResponse<void>> changePassword(ChangePasswordRequest request) {
    return _client.post<void>(
      ApiEndpoints.changePassword,
      data: request.toJson(),
    );
  }

  Future<ApiResponse<void>> updateFcmToken(
    UpdateFcmTokenRequest request, {
    bool useVendorEndpoint = false,
  }) {
    return _client.post<void>(
      useVendorEndpoint
          ? ApiEndpoints.vendorUpdateFcmToken
          : ApiEndpoints.updateFcmToken,
      data: <String, dynamic>{
        ...request.toJson(vendorOnly: useVendorEndpoint),
        '_method': 'PUT',
      },
    );
  }

  Future<ApiResponse<void>> forgotPassword(ForgotPasswordRequest request) {
    return _client.post<void>(
      ApiEndpoints.forgotPassword,
      data: request.toJson(),
      requiresAuth: false,
    );
  }

  Future<ApiResponse<void>> verifyResetToken(VerifyResetTokenRequest request) {
    return _client.post<void>(
      ApiEndpoints.verifyResetToken,
      data: request.toJson(),
      requiresAuth: false,
    );
  }

  Future<ApiResponse<void>> resetPassword(ResetPasswordRequest request) {
    return _client.post<void>(
      ApiEndpoints.resetPassword,
      data: <String, dynamic>{
        ...request.toJson(),
        '_method': 'PUT',
      },
      requiresAuth: false,
    );
  }

  Future<ApiResponse<void>> logout() {
    return _client.post<void>(ApiEndpoints.logout);
  }
}
