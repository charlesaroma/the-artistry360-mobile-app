import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/domain/use_cases/more_like_this.dart';

import '../../../testing/models/films.dart';

void main() {
  test('same type and shared genres first, then most watched; never itself', () {
    final me = film('me', categoryIds: ['drama', 'crime']);
    final all = [
      me,
      film('both', categoryIds: ['drama', 'crime'], views: 1),
      film('type', views: 99),
      film('genre', type: 'short', categoryIds: ['drama'], views: 50),
      film('none', type: 'class'),
    ];
    expect(moreLikeThis(me, all).map((f) => f.id), ['both', 'type', 'genre']);
    expect(moreLikeThis(me, all, limit: 1).map((f) => f.id), ['both']);
  });
}
