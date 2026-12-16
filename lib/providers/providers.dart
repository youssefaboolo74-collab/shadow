import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/breach.dart';
import '../models/chat_message.dart';
import '../models/scan.dart';
import '../services/auth_service.dart';
import '../services/breach_service.dart';
import '../services/chat_repository.dart';
import '../services/image_service.dart';
import '../services/password_service.dart';
import '../services/scan_repository.dart';

final httpProvider = Provider((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final authServiceProvider =
    Provider((ref) => AuthService(FirebaseAuth.instance));
final userProvider =
    StreamProvider((ref) => ref.watch(authServiceProvider).changes);

final breachServiceProvider =
    Provider((ref) => BreachService(ref.watch(httpProvider)));
final passwordServiceProvider =
    Provider((ref) => PasswordService(ref.watch(httpProvider)));

final scanRepositoryProvider = Provider((ref) {
  final uid = ref.watch(userProvider.select((u) => u.valueOrNull?.uid));
  return uid == null
      ? null
      : ScanRepository(FirebaseFirestore.instance, uid);
});

final scansProvider = StreamProvider<List<Scan>>(
  (ref) => ref.watch(scanRepositoryProvider)?.watch() ?? Stream.value([]),
);

/// null state = nothing checked yet.
class EmailCheck extends AutoDisposeAsyncNotifier<BreachReport?> {
  @override
  Future<BreachReport?> build() async => null;

  Future<void> run() async {
    final email = ref.read(userProvider).valueOrNull?.email;
    if (email == null) return;
    final service = ref.read(breachServiceProvider);
    final repository = ref.read(scanRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final report = await service.checkEmail(email);
      repository
          ?.save(Scan(type: ScanType.email, findings: report.breaches.length))
          .ignore();
      return report;
    });
  }
}

final emailCheckProvider =
    AsyncNotifierProvider.autoDispose<EmailCheck, BreachReport?>(
        EmailCheck.new);

class PasswordCheck extends AutoDisposeAsyncNotifier<int?> {
  @override
  Future<int?> build() async => null;

  Future<void> run(String password) async {
    final service = ref.read(passwordServiceProvider);
    final repository = ref.read(scanRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final count = await service.timesLeaked(password);
      // Only the count is stored, never the password or its hash.
      repository
          ?.save(Scan(type: ScanType.password, findings: count))
          .ignore();
      return count;
    });
  }
}

final passwordCheckProvider =
    AsyncNotifierProvider.autoDispose<PasswordCheck, int?>(PasswordCheck.new);

class ImageCheck extends AutoDisposeAsyncNotifier<ImageReport?> {
  @override
  Future<ImageReport?> build() async => null;

  Future<void> run(String path) async {
    // Stay alive while the gallery is open and the image is processed.
    final link = ref.keepAlive();
    final repository = ref.read(scanRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final bytes = await File(path).readAsBytes();
      final report = await ImageService().scan(path, bytes);
      repository
          ?.save(Scan(type: ScanType.image, findings: report.findings))
          .ignore();
      return report;
    });
    link.close();
  }
}

final imageCheckProvider =
    AsyncNotifierProvider.autoDispose<ImageCheck, ImageReport?>(ImageCheck.new);

final chatRepositoryProvider = Provider<ChatRepository?>((ref) {
  final user = ref.watch(userProvider).valueOrNull;
  if (user == null) return null;
  final name = (user.email ?? 'user').split('@').first;
  return ChatRepository(FirebaseFirestore.instance, user.uid, name);
});

final messagesProvider = StreamProvider<List<ChatMessage>>(
  (ref) => ref.watch(chatRepositoryProvider)?.watch() ?? Stream.value([]),
);
