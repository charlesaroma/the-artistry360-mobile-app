// ─── Library (demo) ───────────────────────────────────────────────
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:artistry360_stream/data/model/library_api_model.dart';
import 'package:artistry360_stream/data/repositories/library/library_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/library.dart';
import 'package:artistry360_stream/domain/models/member.dart';

/// The library on the device, one per member, stored as the API's JSON.
/// Behaves like the server: writes land, then the next load reflects them;
/// signed out, the library is empty and writes are refused.
class LibraryRepositoryLocal implements LibraryRepository {
  LibraryRepositoryLocal(this._currentMember, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final Member? Function() _currentMember;
  final DateTime Function() _now;

  String _key() => 'a360.demo.library.${(_currentMember() ?? (throw const Unauthorized())).id}';

  Future<Library> _read() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key());
    return raw == null ? Library.empty : LibraryApiModel.fromJson(jsonDecode(raw) as Map<String, dynamic>).toEntity();
  }

  Future<void> _write(Library Function(Library) change) async {
    await demoLatency(150);
    final next = change(await _read());
    await (await SharedPreferences.getInstance()).setString(_key(), jsonEncode(LibraryApiModel.fromEntity(next).toJson()));
  }

  @override
  Future<Library> load() async {
    await demoLatency(200);
    return _currentMember() == null ? Library.empty : _read();
  }

  @override
  Future<void> addToList(String titleId) => _write((l) => l.copyWith(watchlist: [titleId, ...l.watchlist.where((id) => id != titleId)]));

  @override
  Future<void> removeFromList(String titleId) => _write((l) => l.copyWith(watchlist: [...l.watchlist.where((id) => id != titleId)]));

  @override
  Future<void> rate(String titleId, Rating? rating) => _write((l) {
        final ratings = {...l.ratings}..remove(titleId);
        return l.copyWith(ratings: rating == null ? ratings : {...ratings, titleId: rating});
      });

  @override
  Future<void> saveProgress({required String titleId, String? episodeId, required double seconds, required double duration, bool done = false}) =>
      _write((l) {
        final p = Progress(seconds: seconds, duration: duration, updatedAt: _now(), episodeId: episodeId, done: done && episodeId == null);
        return l.copyWith(
          progress: {...l.progress, titleId: p},
          episodes: episodeId == null
              ? null
              : {...l.episodes, episodeId: Progress(seconds: seconds, duration: duration, updatedAt: p.updatedAt, done: done)},
        );
      });

  @override
  Future<void> removeProgress(String titleId) => _write((l) => l.copyWith(progress: {...l.progress}..remove(titleId)));

  @override
  Future<void> clearProgress() => _write((l) => l.copyWith(progress: const {}, episodes: const {}));
}
