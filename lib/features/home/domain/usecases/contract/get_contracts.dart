import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';

/// Returns all contracts, newest first.
class GetContracts {
  const GetContracts(this._repository);

  final ContractRepository _repository;

  Future<List<Contract>> call() => _repository.getAll();
}
