import 'package:shared/shared.dart';

/// The most that the database accepts: a million pounds.
const _maxPricePiasters = 100000000;

enum AmountProblem {
  invalid,

  /// The price is less than the call-out fee, which can no longer change.
  belowFee,

  /// The fee or the deposit is more than the price.
  abovePrice,
}

/// The terms of an offer or a proposal while they are written. The amounts are
/// in pounds, as typed.
class TermsDraft {
  const TermsDraft({
    this.price = '',
    this.fee = '',
    this.deposit = '',
    this.arrival,
    this.agreedFeePiasters,
  });

  /// Starts with [terms], whose call-out fee is already agreed.
  TermsDraft.from(Terms terms, {required int this.agreedFeePiasters})
    : price = _pounds(terms.pricePiasters),
      fee = '',
      deposit = _pounds(terms.depositPiasters),
      arrival = terms.arrivalAt;

  final String price;
  final String fee;

  /// Blank for none.
  final String deposit;
  final DateTime? arrival;

  /// The call-out fee when it can no longer change. It replaces [fee].
  final int? agreedFeePiasters;

  /// The amount as the user would type it. Nothing for zero.
  static String _pounds(int piasters) {
    if (piasters == 0) return '';
    final pounds = '${piasters ~/ 100}';
    final remainder = piasters % 100;
    return remainder == 0 ? pounds : '$pounds.${'$remainder'.padLeft(2, '0')}';
  }

  int? get _pricePiasters => tryParsePounds(price);

  int? get _depositPiasters =>
      deposit.trim().isEmpty ? 0 : tryParsePounds(deposit);

  int? get _feePiasters => agreedFeePiasters ?? tryParsePounds(fee);

  AmountProblem? get priceProblem {
    final price = _pricePiasters;
    if (price == null || price == 0 || price > _maxPricePiasters) {
      return AmountProblem.invalid;
    }
    final agreedFee = agreedFeePiasters;
    return agreedFee != null && price < agreedFee
        ? AmountProblem.belowFee
        : null;
  }

  AmountProblem? get feeProblem => _partProblem(_feePiasters);

  AmountProblem? get depositProblem => _partProblem(_depositPiasters);

  /// Neither the fee nor the deposit can be more than the price.
  AmountProblem? _partProblem(int? piasters) {
    if (piasters == null) return AmountProblem.invalid;
    final price = _pricePiasters;
    return price != null && piasters > price ? AmountProblem.abovePrice : null;
  }

  /// The values to send. Null while one of them is missing or wrong.
  ({Terms terms, int cancellationFeePiasters})? get complete {
    final arrival = this.arrival;
    if (arrival == null ||
        priceProblem != null ||
        feeProblem != null ||
        depositProblem != null) {
      return null;
    }
    return (
      terms: Terms(
        pricePiasters: _pricePiasters!,
        arrivalAt: arrival,
        depositPiasters: _depositPiasters!,
      ),
      cancellationFeePiasters: _feePiasters!,
    );
  }

  TermsDraft copyWith({
    String? price,
    String? fee,
    String? deposit,
    DateTime? Function()? arrival,
  }) => TermsDraft(
    price: price ?? this.price,
    fee: fee ?? this.fee,
    deposit: deposit ?? this.deposit,
    arrival: arrival == null ? this.arrival : arrival(),
    agreedFeePiasters: agreedFeePiasters,
  );
}
