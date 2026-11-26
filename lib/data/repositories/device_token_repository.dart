import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/config/api_config.dart';
import 'guru_auth_repository.dart';

class DeviceTokenRepository {
  final GuruAuthRepository _authRepository;
  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 15);

  DeviceTokenRepository({
    required GuruAuthRepository authRepository,
    http.Client? client,
  }) : _authRepository = authRepository,
       _client = client ?? http.Client();

  Future<void> registerToken(String token) async {
    final accessToken = await _authRepository.bacaAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw const GuruAuthException(
        'Sesi Guru tidak ditemukan. Silakan login kembali.',
      );
    }

    final baseUrl = ApiConfig.baseUrl.replaceFirst(RegExp(r'/+$'), '');

    final response = await _client
        .post(
          Uri.parse('$baseUrl/guru/device-token'),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
          body: jsonEncode({
            'token': token,
            'platform': defaultTargetPlatform == TargetPlatform.iOS
                ? 'ios'
                : 'android',
          }),
        )
        .timeout(_timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GuruAuthException(
        'Gagal menyimpan token perangkat: ${response.body}',
      );
    }
  }

  Future<void> registerCurrentToken() async {
    final token = await FirebaseMessaging.instance.getToken();

    if (token == null || token.isEmpty) return;

    await registerToken(token);
  }

  Future<void> hapusToken(String token) async {
    final accessToken = await _authRepository.bacaAccessToken();

    if (accessToken == null || accessToken.isEmpty) return;

    final baseUrl = ApiConfig.baseUrl.replaceFirst(RegExp(r'/+$'), '');

    final response = await _client
        .delete(
          Uri.parse('$baseUrl/guru/device-token'),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
          body: jsonEncode({'token': token}),
        )
        .timeout(_timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GuruAuthException(
        'Gagal menghapus token perangkat: ${response.body}',
      );
    }
  }
}
