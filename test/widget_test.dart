import 'package:flutter_test/flutter_test.dart';
import 'package:kalan/model.dart';
import 'package:kalan/social.dart';

void main() {
  test('綠葉對高血壓同糖尿病分數高', () {
    final place = places.firstWhere((p) => p.id == 'green-leaf');
    final result = scorePlace(
      place,
      [ConditionId.hypertension, ConditionId.diabetes],
      reviewsFor(place.id, <Review>[]),
    );
    expect(result.score, greaterThan(85));
    expect(result.label, '非常適合');
  });

  test('糖水舖對糖尿病要謹慎', () {
    final place = places.firstWhere((p) => p.id == 'bo-lin-sweet');
    final result = scorePlace(place, [ConditionId.diabetes], reviewsFor(place.id, const []));
    expect(result.score, lessThan(50));
  });

  test('好友分享唔會推介低分糖水', () {
    final ranked = rankPlaces([ConditionId.hypertension, ConditionId.diabetes], const []);
    final picks = suggestPlaces(ranked: ranked, friends: seedFriends(), posts: seedPosts());
    final ids = picks.map((pick) => pick.ranked.place.id).toList();
    expect(ids, contains('green-leaf'));
    expect(ids, isNot(contains('bo-lin-sweet')));
    expect(picks.first.reason, contains('蒸魚茸豆腐'));
  });
}