import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/features/home/data/models/contract_model.dart';
import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';

/// Hive-backed implementation of [ContractRepository].
class ContractRepositoryImpl implements ContractRepository {
  ContractRepositoryImpl(this._hiveService);

  final HiveService _hiveService;

  static const String _box = HiveService.contractsBox;

  @override
  Future<List<Contract>> getAll() async {
    final List<Contract> contracts = _hiveService
        .getAll<ContractModel>(_box)
        .map((ContractModel model) => model.toEntity())
        .toList();
    contracts
        .sort((Contract a, Contract b) => b.createdAt.compareTo(a.createdAt));
    return contracts;
  }

  @override
  Future<Contract?> getById(String id) async =>
      _hiveService.getById<ContractModel>(_box, id)?.toEntity();

  @override
  Future<List<Contract>> getByUnitId(String unitId) async {
    final List<Contract> all = await getAll();
    return all.where((Contract c) => c.unitId == unitId).toList();
  }

  @override
  Future<List<Contract>> getByUnitIds(Iterable<String> unitIds) async {
    final Set<String> targets = unitIds.toSet();
    if (targets.isEmpty) return <Contract>[];
    final List<Contract> all = await getAll();
    return all.where((Contract c) => targets.contains(c.unitId)).toList();
  }

  @override
  Future<List<Contract>> getByTenantId(String tenantId) async {
    final List<Contract> all = await getAll();
    return all.where((Contract c) => c.tenantId == tenantId).toList();
  }

  @override
  Future<void> add(Contract contract) => _save(contract);

  @override
  Future<void> update(Contract contract) => _save(contract);

  @override
  Future<void> delete(String id) => _hiveService.delete(_box, id);

  @override
  Future<void> deleteMany(Iterable<String> ids) =>
      _hiveService.deleteAll(_box, ids);

  Future<void> _save(Contract contract) => _hiveService.put(
        _box,
        contract.id,
        ContractModel.fromEntity(contract),
      );
}
