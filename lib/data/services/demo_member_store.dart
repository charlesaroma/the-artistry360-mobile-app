// ─── Demo Member Store ────────────────────────────────────────────
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:artistry360_stream/data/model/member_api_model.dart';
import 'package:artistry360_stream/domain/models/member.dart';

/// The demo's signed-in member, in secure storage, so the demo stays signed
/// in across restarts. The demo auth, payments and account repositories all
/// read and write it here, the way the real ones share the server's record.
class DemoMemberStore {
  DemoMemberStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const _key = 'a360.demo_member';

  /// Who is signed in right now (the real API knows this from the token).
  Member? current;

  Future<Member?> read() async {
    final raw = await _storage.read(key: _key);
    return current = raw == null ? null : MemberApiModel.fromJson(jsonDecode(raw) as Map<String, dynamic>).toEntity();
  }

  Future<Member> save(Member member) async {
    await _storage.write(key: _key, value: jsonEncode(MemberApiModel.fromEntity(member).toJson()));
    return current = member;
  }

  Future<void> clear() async {
    current = null;
    await _storage.delete(key: _key);
  }
}
