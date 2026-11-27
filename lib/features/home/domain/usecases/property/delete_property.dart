import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';
import 'package:ejari/features/home/domain/repositories/payment_repository.dart';
import 'package:ejari/features/home/domain/repositories/property_repository.dart';
import 'package:ejari/features/home/domain/repositories/service_repository.dart';
import 'package:ejari/features/home/domain/repositories/unit_repository.dart';

/// Deletes a property together with all of its units, their services,
/// their contracts, and those contracts' payments.
///
/// The UI must confirm with the user before invoking this use case.
class DeleteProperty {
  const DeleteProperty(
    this._propertyRepository,
    this._unitRepository,
    this._serviceRepository,
    this._contractRepository,
    this._paymentRepository,
  );

  final PropertyRepository _propertyRepository;
  final UnitRepository _unitRepository;
  final ServiceRepository _serviceRepository;
  final ContractRepository _contractRepository;
  final PaymentRepository _paymentRepository;

  Future<void> call(String propertyId) async {
    final List<Unit> units = await _unitRepository.getByPropertyId(propertyId);
    final List<String> unitIds = units.map((Unit unit) => unit.id).toList();

    if (unitIds.isNotEmpty) {
      await _serviceRepository.deleteByUnitIds(unitIds);

      final List<Contract> contracts =
          await _contractRepository.getByUnitIds(unitIds);
      final List<String> contractIds =
          contracts.map((Contract contract) => contract.id).toList();

      if (contractIds.isNotEmpty) {
        await _paymentRepository.deleteByContractIds(contractIds);
        await _contractRepository.deleteMany(contractIds);
      }

      await _unitRepository.deleteMany(unitIds);
    }

    await _propertyRepository.delete(propertyId);
  }
}
