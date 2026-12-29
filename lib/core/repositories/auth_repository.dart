import 'package:get/get.dart';

import '../network/api_exceptions.dart';
import '../notifications/fcm_service.dart';
import '../services/auth_session_service.dart';
import '../services/local_storage_service.dart';
import 'package:burrfy_kitchen/features/authentication/models/change_password_request.dart';
import 'package:burrfy_kitchen/features/authentication/models/forgot_password_request.dart';
import 'package:burrfy_kitchen/features/authentication/models/kitchen_me_response.dart';
import 'package:burrfy_kitchen/features/authentication/models/kitchen_user.dart';
import 'package:burrfy_kitchen/features/authentication/models/login_request.dart';
import 'package:burrfy_kitchen/features/authentication/models/login_response.dart';
import 'package:burrfy_kitchen/features/authentication/models/reset_password_request.dart';
import 'package:burrfy_kitchen/features/authentication/models/update_fcm_token_request.dart';
import 'package:burrfy_kitchen/features/authentication/models/verify_reset_token_request.dart';
import '../services/auth_service.dart';

abstract class AuthRepository {
  Future<LoginResponse> login(
    LoginRequest request, {
    Duration fallbackSessionDuration = const Duration(days: 30),
  });
  Future<KitchenMeResponse> fetchAndSaveMe();
  Future<KitchenUser> getMe();
  Future<void> changePassword(ChangePasswordRequest request);
  Future<void> updateFcmToken(
    UpdateFcmTokenRequest request, {
    bool useVendorEndpoint = false,
  });
  Future<void> forgotPassword(String email);
  Future<void> verifyResetToken(String email, String resetToken);
  Future<void> resetPassword(ResetPasswordRequest request);
  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._service, this._session);

  final AuthService _service;
  final AuthSessionService _session;

  @override
  Future<LoginResponse> login(
    LoginRequest request, {
    Duration fallbackSessionDuration = const Duration(days: 30),
  }) async {
    final response = await _service.login(request);
    final payload = response.data;
    if (payload == null || payload.token.trim().isEmpty) {
      throw const ParseException('Login succeeded but no token was returned.');
    }

    final expiresAt =
        payload.expiresAt ?? DateTime.now().toUtc().add(fallbackSessionDuration);

    await _session.saveSession(
      token: payload.token,
      expiresAt: expiresAt,
      email: payload.user?.email ?? request.email,
      name: payload.user?.fullName,
      restaurantId: payload.restaurantId ?? payload.user?.restaurantId,
      userType: payload.userType,
      role: payload.role ?? payload.user?.role,
      modules: payload.modules,
      zoneWiseTopic: payload.zoneWiseTopic,
    );

    return payload;
  }

  @override
  Future<KitchenMeResponse> fetchAndSaveMe() async {
    final response = await _service.getMe();
    final me = response.data;
    if (me == null) {
      throw const ParseException('Unable to parse kitchen profile.');
    }
    if (Get.isRegistered<LocalStorageService>()) {
      final storage = Get.find<LocalStorageService>();
      await storage.init();
      await storage.saveKitchenMe(me);
    }
    return me;
  }

  @override
  Future<KitchenUser> getMe() async {
    final me = await fetchAndSaveMe();
    final user = me.user;
    if (user == null) {
      throw const ParseException('Unable to parse user profile.');
    }
    return user;
  }

  @override
  Future<void> changePassword(ChangePasswordRequest request) async {
    await _service.changePassword(request);
  }

  @override
  Future<void> updateFcmToken(
    UpdateFcmTokenRequest request, {
    bool useVendorEndpoint = false,
  }) async {
    await _service.updateFcmToken(request, useVendorEndpoint: useVendorEndpoint);
  }

  @override
  Future<void> forgotPassword(String email) async {
    await _service.forgotPassword(ForgotPasswordRequest(email: email));
  }

  @override
  Future<void> verifyResetToken(String email, String resetToken) async {
    await _service.verifyResetToken(
      VerifyResetTokenRequest(email: email, resetToken: resetToken),
    );
  }

  @override
  Future<void> resetPassword(ResetPasswordRequest request) async {
    await _service.resetPassword(request);
  }

  @override
  Future<void> logout() async {
    try {
      await _service.logout();
    } on UnauthorizedException {
      await FcmService().onSessionEnded();
      await _session.clearSession();
      rethrow;
    }
    await FcmService().onSessionEnded();
    await _session.clearSession();
  }
}
