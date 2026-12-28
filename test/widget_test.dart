import 'package:flutter_test/flutter_test.dart';
import 'package:kalan/model.dart';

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
}
