import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/features/home/data/models/payment_model.dart';
import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/domain/repositories/payment_repository.dart';

/// Hive-backed implementation of [PaymentRepository].
class PaymentRepositoryImpl implements PaymentRepository {
  PaymentRepositoryImpl(this._hiveService);

  final HiveService _hiveService;

  static const String _box = HiveService.paymentsBox;

  @override
  Future<List<Payment>> getAll() async {
    final List<Payment> payments = _hiveService
        .getAll<PaymentModel>(_box)
        .map((PaymentModel model) => model.toEntity())
        .toList();
    payments.sort(
      (Payment a, Payment b) => b.paymentDate.compareTo(a.paymentDate),
    );
    return payments;
  }

  @override
  Future<Payment?> getById(String id) async =>
      _hiveService.getById<PaymentModel>(_box, id)?.toEntity();

  @override
  Future<List<Payment>> getByContractId(String contractId) async {
    final List<Payment> all = await getAll();
    return all.where((Payment p) => p.contractId == contractId).toList();
  }

  @override
  Future<void> add(Payment payment) => _save(payment);

  @override
  Future<void> update(Payment payment) => _save(payment);

  @override
  Future<void> delete(String id) => _hiveService.delete(_box, id);

  @override
  Future<void> deleteByContractIds(Iterable<String> contractIds) {
    final Set<String> targets = contractIds.toSet();
    if (targets.isEmpty) return Future<void>.value();
    final List<String> ids = _hiveService
        .getAll<PaymentModel>(_box)
        .where((PaymentModel p) => targets.contains(p.contractId))
        .map((PaymentModel p) => p.id)
        .toList();
    return _hiveService.deleteAll(_box, ids);
  }

  Future<void> _save(Payment payment) => _hiveService.put(
        _box,
        payment.id,
        PaymentModel.fromEntity(payment),
      );
}
