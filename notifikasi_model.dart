[1mdiff --git a/lib/features/guru/auth/guru_login_page.dart b/lib/features/guru/auth/guru_login_page.dart[m
[1mindex efe9aca..60c5fc5 100644[m
[1m--- a/lib/features/guru/auth/guru_login_page.dart[m
[1m+++ b/lib/features/guru/auth/guru_login_page.dart[m
[36m@@ -1,10 +1,14 @@[m
[32m+[m[32mimport 'dart:async';[m
 import 'package:flutter/material.dart';[m
[32m+[m[32mimport 'package:flutter/foundation.dart';[m
 [m
 import '../../../data/repositories/guru_auth_repository.dart';[m
 import 'guru_forgot_password_page.dart';[m
 import 'guru_register_page.dart';[m
 import '../profil/ganti_password_page.dart';[m
 import '../../../shared/widgets/epkl_colors.dart';[m
[32m+[m[32mimport '../../../data/repositories/device_token_repository.dart';[m
[32m+[m[32mimport '../../../data/repositories/device_token_repository.dart';[m
 import '../main/main_page.dart';[m
 [m
 const _latarLogin = Color(0xFFF2F7FD);[m
[36m@@ -37,6 +41,20 @@[m [mclass _GuruLoginPageState extends State<GuruLoginPage> {[m
     super.dispose();[m
   }[m
 [m
[32m+[m[32m  void _sinkronkanTokenPerangkat() {[m
[32m+[m[32m    unawaited(() async {[m
[32m+[m[32m      try {[m
[32m+[m[32m        await DeviceTokenRepository([m
[32m+[m[32m          authRepository: widget.repository,[m
[32m+[m[32m        ).registerCurrentToken();[m
[32m+[m
[32m+[m[32m        debugPrint('FCM: token perangkat berhasil disinkronkan.');[m
[32m+[m[32m      } catch (error) {[m
[32m+[m[32m        debugPrint('FCM: gagal menyinkronkan token: $error');[m
[32m+[m[32m      }[m
[32m+[m[32m    }());[m
[32m+[m[32m  }[m
[32m+[m
   Future<void> _masuk() async {[m
     if (_loading || !_formKey.currentState!.validate()) return;[m
 [m
[36m@@ -56,6 +74,7 @@[m [mclass _GuruLoginPageState extends State<GuruLoginPage> {[m
           'Sesi tidak valid atau akun ini bukan akun Guru.',[m
         );[m
       }[m
[32m+[m[32m      _sinkronkanTokenPerangkat();[m
       if (!mounted) return;[m
       final navigator = Navigator.of(context);[m
       if (session.wajibGantiPassword) {[m
[36m@@ -90,7 +109,6 @@[m [mclass _GuruLoginPageState extends State<GuruLoginPage> {[m
   String? _validasiIdentifier(String? value) {[m
     if (value == null || value.trim().isEmpty) {[m
       return 'NIP, email, atau username wajib diisi';[m
[31m-      return 'Username wajib diisi';[m
     }[m
     return null;[m
   }[m
[1mdiff --git a/lib/features/guru/auth/guru_splash_page.dart b/lib/features/guru/auth/guru_splash_page.dart[m
[1mindex dc5a397..f42587b 100644[m
[1m--- a/lib/features/guru/auth/guru_splash_page.dart[m
[1m+++ b/lib/features/guru/auth/guru_splash_page.dart[m
[36m@@ -1,8 +1,11 @@[m
[32m+[m[32mimport 'dart:async';[m
 import 'package:flutter/material.dart';[m
 import 'package:flutter/services.dart';[m
[32m+[m[32mimport 'package:flutter/foundation.dart';[m
 [m
 import '../../../data/models/guru_auth_session.dart';[m
 import '../../../data/repositories/guru_auth_repository.dart';[m
[32m+[m[32mimport '../../../data/repositories/device_token_repository.dart';[m
 import '../main/main_page.dart';[m
 import '../profil/ganti_password_page.dart';[m
 import 'guru_login_page.dart';[m
[36m@@ -25,6 +28,20 @@[m [mclass _GuruSplashPageState extends State<GuruSplashPage> {[m
     _periksaSesi();[m
   }[m
 [m
[32m+[m[32m  void _sinkronkanTokenPerangkat() {[m
[32m+[m[32m    unawaited(() async {[m
[32m+[m[32m      try {[m
[32m+[m[32m        await DeviceTokenRepository([m
[32m+[m[32m          authRepository: widget.repository,[m
[32m+[m[32m        ).registerCurrentToken();[m
[32m+[m
[32m+[m[32m        debugPrint('FCM: token perangkat berhasil disinkronkan.');[m
[32m+[m[32m      } catch (error) {[m
[32m+[m[32m        debugPrint('FCM: gagal menyinkronkan token: $error');[m
[32m+[m[32m      }[m
[32m+[m[32m    }());[m
[32m+[m[32m  }[m
[32m+[m
   Future<void> _periksaSesi() async {[m
     GuruAuthSession? session;[m
     try {[m
[36m@@ -35,6 +52,10 @@[m [mclass _GuruSplashPageState extends State<GuruSplashPage> {[m
 [m
     await Future<void>.delayed(const Duration(milliseconds: 1800));[m
     if (!mounted) return;[m
[32m+[m
[32m+[m[32m    if (session?.isValidGuruSession == true) {[m
[32m+[m[32m      _sinkronkanTokenPerangkat();[m
[32m+[m[32m    }[m
     final navigator = Navigator.of(context);[m
     final Widget tujuan;[m
     if (session?.isValidGuruSession != true) {[m
[1mdiff --git a/lib/main.dart b/lib/main.dart[m
[1mindex 2c6a282..b5981a9 100644[m
[1m--- a/lib/main.dart[m
[1m+++ b/lib/main.dart[m
[36m@@ -1,17 +1,22 @@[m
 import 'dart:async';[m
 [m
 import 'package:app_links/app_links.dart';[m
[32m+[m[32mimport 'package:firebase_core/firebase_core.dart';[m
 import 'package:flutter/material.dart';[m
 import 'package:intl/date_symbol_data_local.dart';[m
[32m+[m[32mimport 'package:firebase_messaging/firebase_messaging.dart';[m
[32m+[m[32mimport 'services/fcm_service.dart';[m
 [m
 import 'data/repositories/guru_auth_repository.dart';[m
 import 'data/repositories/guru_auth_repository_api.dart';[m
[32m+[m[32mimport 'data/repositories/device_token_repository.dart';[m
 import 'features/guru/auth/guru_reset_password_page.dart';[m
 import 'features/guru/auth/guru_splash_page.dart';[m
 import 'features/guru/informasi_jurnal/informasi_jurnal_page.dart';[m
 import 'features/guru/notifikasi/notifikasi_route.dart';[m
 import 'features/guru/presensi/buat_presensi.dart';[m
 import 'shared/widgets/epkl_widgets.dart';[m
[32m+[m[32mimport 'firebase_options.dart';[m
 [m
 // Repository autentikasi Guru digunakan bersama oleh halaman aplikasi.[m
 final guruAuthRepository = GuruAuthRepositoryApi();[m
[36m@@ -19,6 +24,15 @@[m [mfinal guruAuthRepository = GuruAuthRepositoryApi();[m
 void main() async {[m
   WidgetsFlutterBinding.ensureInitialized();[m
 [m
[32m+[m[32m  // Inisialisasi Firebase.[m
[32m+[m[32m  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);[m
[32m+[m
[32m+[m[32m  // Mendaftarkan handler untuk pesan FCM saat aplikasi background.[m
[32m+[m[32m  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);[m
[32m+[m
[32m+[m[32m  // Menginisialisasi layanan FCM dan notifikasi lokal.[m
[32m+[m[32m  await FcmService.initialize();[m
[32m+[m
   // Inisialisasi format tanggal bahasa Indonesia.[m
   await initializeDateFormatting('id_ID', null);[m
 [m
[36m@@ -40,12 +54,26 @@[m [mclass _MyAppState extends State<MyApp> {[m
   final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();[m
   StreamSubscription<Uri>? _linkSubscription;[m
   Uri? _lastHandledLink;[m
[32m+[m[32m  StreamSubscription<String>? _fcmTokenRefreshSubscription;[m
 [m
   @override[m
   void initState() {[m
     super.initState();[m
 [m
     _repository = widget.repository ?? guruAuthRepository;[m
[32m+[m[32m    _fcmTokenRefreshSubscription = FcmService.onTokenRefresh.listen(([m
[32m+[m[32m      token,[m
[32m+[m[32m    ) async {[m
[32m+[m[32m      try {[m
[32m+[m[32m        await DeviceTokenRepository([m
[32m+[m[32m          authRepository: _repository,[m
[32m+[m[32m        ).registerToken(token);[m
[32m+[m
[32m+[m[32m        debugPrint('FCM: token perangkat berhasil diperbarui.');[m
[32m+[m[32m      } catch (error) {[m
[32m+[m[32m        debugPrint('FCM: gagal memperbarui token: $error');[m
[32m+[m[32m      }[m
[32m+[m[32m    });[m
     _appLinks = AppLinks();[m
     _linkSubscription = _appLinks.uriLinkStream.listen([m
       _handleIncomingLink,[m
