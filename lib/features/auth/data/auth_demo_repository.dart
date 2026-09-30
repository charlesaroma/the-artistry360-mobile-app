import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/errors/failure.dart';
import '../domain/auth_repository.dart';
import '../domain/member.dart';
import 'member_dto.dart';

/// Demo sign-in until the API is live: any email, a password of 8+ characters.
/// Remembered in secure storage, so the demo stays signed in across restarts.
class AuthDemoRepository implements AuthRepository {
  AuthDemoRepository([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const _key = 'a360.demo_member';

  @override
  Future<Member?> restore() async {
    final raw = await _storage.read(key: _key);
    return raw == null ? null : MemberDto.fromJson(jsonDecode(raw) as Map<String, dynamic>).toEntity();
  }

  @override
  Future<Member> signIn({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (password.length < 8) throw const Invalid("That email and password don't match.");
    final member = Member(id: 'm_demo', name: email.split('@').first, email: email.trim().toLowerCase());
    await _storage.write(key: _key, value: jsonEncode(MemberDto.fromEntity(member).toJson()));
    return member;
  }

  @override
  Future<void> signOut() => _storage.delete(key: _key);
}
