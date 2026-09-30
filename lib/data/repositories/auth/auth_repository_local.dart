// ─── Auth (demo) ──────────────────────────────────────────────────
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:artistry360_stream/data/model/member_api_model.dart';
import 'package:artistry360_stream/data/repositories/auth/auth_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/use_cases/validate_input.dart';

/// Demo sign-in until the API is live: any email with a password of 8+
/// characters; phone code 123456. The demo member has an active plan and has
/// bought Boda Nights, so both open and locked titles show. Remembered in
/// secure storage, so the demo stays signed in across restarts.
class AuthRepositoryLocal implements AuthRepository {
  AuthRepositoryLocal([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const _key = 'a360.demo_member';

  /// Who is signed in on this device, for the other demo repositories (the
  /// real API knows the member from the access token instead).
  Member? current;

  /// The phone code the demo accepts.
  static const demoOtp = '123456';

  @override
  Future<Member?> restore() async {
    final raw = await _storage.read(key: _key);
    return current = raw == null ? null : MemberApiModel.fromJson(jsonDecode(raw) as Map<String, dynamic>).toEntity();
  }

  Future<Member> _start({required String id, required String name, required String email}) async {
    final member = Member(
      id: id,
      name: name,
      email: email,
      subscription: Subscription(planId: 'plan_monthly', status: 'active', renewsAt: DateTime.now().add(const Duration(days: 23))),
      purchases: const ['ttl_004'],
    );
    await _storage.write(key: _key, value: jsonEncode(MemberApiModel.fromEntity(member).toJson()));
    return current = member;
  }

  String _nameFrom(String email) {
    final local = email.split('@').first;
    return local.isEmpty ? 'Member' : '${local[0].toUpperCase()}${local.substring(1)}';
  }

  @override
  Future<Member> signIn({required String email, required String password}) async {
    await demoLatency(500);
    if (emailProblem(email) != null || passwordProblem(password) != null) throw const Invalid("That email and password don't match.");
    final e = email.trim().toLowerCase();
    return _start(id: 'm_demo', name: _nameFrom(e), email: e);
  }

  @override
  Future<Member> signUp({required String name, required String email, required String password}) async {
    await demoLatency(600);
    final problems = {
      'name': ?nameProblem(name),
      'email': ?emailProblem(email),
      'password': ?passwordProblem(password),
    };
    if (problems.isNotEmpty) throw Invalid('Check the highlighted fields.', fieldErrors: problems);
    return _start(id: 'm_demo', name: name.trim(), email: email.trim().toLowerCase());
  }

  @override
  Future<Member> signInWithGoogle() async {
    await demoLatency(700);
    return _start(id: 'm_demo_google', name: 'Demo Member', email: 'demo.member@gmail.com');
  }

  @override
  Future<Member> signInWithApple() async {
    await demoLatency(700);
    return _start(id: 'm_demo_apple', name: 'Demo Member', email: 'demo@privaterelay.appleid.com');
  }

  @override
  Future<void> requestOtp(String phone) async {
    if (normalizePhone(phone) == null) throw const Invalid('Enter a Ugandan mobile number, like 0772 123 456.');
    await demoLatency(500);
  }

  @override
  Future<Member> verifyOtp({required String phone, required String code}) async {
    await demoLatency(500);
    if (code.trim() != demoOtp) throw const Invalid("That code isn't right. Check the text and try again.");
    final p = normalizePhone(phone) ?? phone;
    return _start(id: 'm_demo_phone', name: 'Member ${p.substring(p.length - 3)}', email: '');
  }

  @override
  Future<void> requestPasswordReset(String email) => demoLatency(500);

  @override
  Future<void> signOut() async {
    current = null;
    await _storage.delete(key: _key);
  }
}
