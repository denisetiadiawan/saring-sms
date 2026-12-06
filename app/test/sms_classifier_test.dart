import 'package:flutter_test/flutter_test.dart';
import 'package:saring_sms/main.dart';

import 'support/model_fixture.dart';

void main() {
  late SmsClassifier classifier;

  setUp(() {
    classifier = SmsClassifier.fromJson(modelFixture());
  });

  for (final model in [
    SmsClassifier.naiveBayes,
    SmsClassifier.logisticRegression,
  ]) {
    group(model, () {
      test('classifies each of the three labels', () {
        expect(classifier.predict('kabar', model)?.label, 'Normal');
        expect(classifier.predict('OTP', model)?.label, 'Penipuan');
        expect(classifier.predict('diskon', model)?.label, 'Promosi');
      });

      test('returns no prediction when the text has no known terms', () {
        expect(classifier.predict('xyz qqq', model), isNull);
        expect(classifier.predict('!!!', model), isNull);
      });
    });
  }
}
