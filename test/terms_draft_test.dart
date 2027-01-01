import 'package:flutter_test/flutter_test.dart';
import 'package:provider_app/domain/models/terms_draft.dart';
import 'package:shared/shared.dart';

void main() {
  final arrival = DateTime.utc(2026, 3, 1, 13);

  TermsDraft draftWith({
    String price = '450',
    String fee = '50',
    String deposit = '',
  }) => TermsDraft(price: price, fee: fee, deposit: deposit, arrival: arrival);

  test('the price is more than zero, and at most a million pounds', () {
    for (final price in ['', 'abc', '0', '1000000.01']) {
      expect(draftWith(price: price).priceProblem, AmountProblem.invalid);
    }
    expect(draftWith(price: '0.01').priceProblem, isNull);
    expect(draftWith(price: '1000000').priceProblem, isNull);
  });

  test('the fee and the deposit are at most the price', () {
    final above = draftWith(fee: '450.01', deposit: '451');
    expect(above.feeProblem, AmountProblem.abovePrice);
    expect(above.depositProblem, AmountProblem.abovePrice);
    expect(above.complete, isNull);

    final equal = draftWith(fee: '450', deposit: '450');
    expect(equal.feeProblem, isNull);
    expect(equal.depositProblem, isNull);
  });

  test('the fee is required, and a blank deposit is zero', () {
    expect(draftWith(fee: '').feeProblem, AmountProblem.invalid);
    expect(draftWith(deposit: 'x').depositProblem, AmountProblem.invalid);

    final (:terms, :cancellationFeePiasters) = draftWith(deposit: ' ')
        .complete!;
    expect(terms.pricePiasters, 45000);
    expect(terms.depositPiasters, 0);
    expect(terms.arrivalAt, arrival);
    expect(cancellationFeePiasters, 5000);
  });

  test('is not complete without an arrival time', () {
    expect(draftWith().copyWith(arrival: () => null).complete, isNull);
  });

  test('a proposal keeps the agreed fee, and is not below it', () {
    final draft = TermsDraft.from(
      Terms(pricePiasters: 45050, arrivalAt: arrival),
      agreedFeePiasters: 5000,
    );
    expect(draft.price, '450.50');
    expect(draft.deposit, '');
    expect(draft.complete!.cancellationFeePiasters, 5000);
    expect(draft.copyWith(price: '49.99').priceProblem, AmountProblem.belowFee);
    expect(draft.copyWith(price: '50').priceProblem, isNull);
  });
}
