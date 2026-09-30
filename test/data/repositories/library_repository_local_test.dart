import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:artistry360_stream/data/repositories/library/library_repository_local.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/library.dart';
import 'package:artistry360_stream/domain/models/member.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Member? who;
  final repo = LibraryRepositoryLocal(() => who);
  const nakato = Member(id: 'm1', name: 'Nakato', email: 'n@example.com');
  const ssali = Member(id: 'm2', name: 'Ssali', email: 's@example.com');

  test('signed out: empty, and writes are refused', () async {
    who = null;
    expect((await repo.load()).watchlist, isEmpty);
    expect(repo.addToList('ttl_1'), throwsA(isA<Unauthorized>()));
  });

  test("one member's library never shows for another", () async {
    who = nakato;
    await repo.addToList('ttl_1');
    await repo.rate('ttl_1', Rating.love);
    await repo.saveProgress(titleId: 'ttl_020', episodeId: 'cl_s1e2', seconds: 300, duration: 1600);
    final mine = await repo.load();
    expect(mine.watchlist, ['ttl_1']);
    expect(mine.ratings['ttl_1'], Rating.love);
    expect(mine.progress['ttl_020']?.episodeId, 'cl_s1e2');
    expect(mine.episodes['cl_s1e2']?.seconds, 300);

    who = ssali;
    final theirs = await repo.load();
    expect(theirs.watchlist, isEmpty);
    expect(theirs.progress, isEmpty);
  });

  test('newest on the list first; removing and clearing', () async {
    who = nakato;
    await repo.addToList('a');
    await repo.addToList('b');
    await repo.addToList('a');
    expect((await repo.load()).watchlist, ['a', 'b']);
    await repo.saveProgress(titleId: 'x', seconds: 10, duration: 100);
    await repo.clearProgress();
    expect((await repo.load()).progress, isEmpty);
  });
}
