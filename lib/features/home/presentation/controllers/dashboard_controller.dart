import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/presentation/controllers/contracts_controller.dart';
import 'package:ejari/features/home/presentation/controllers/payments_controller.dart';
import 'package:ejari/features/home/presentation/controllers/properties_controller.dart';
import 'package:ejari/features/home/presentation/controllers/tenants_controller.dart';
import 'package:ejari/features/home/presentation/controllers/units_controller.dart';
import 'package:get/get.dart';

/// Computes reactive dashboard KPIs from the domain controllers' observable
/// lists so the Home Dashboard updates automatically on every mutation.
class DashboardController extends GetxController {
  DashboardController(
    this._propertiesController,
    this._unitsController,
    this._tenantsController,
    this._contractsController,
    this._paymentsController,
  );

  final PropertiesController _propertiesController;
  final UnitsController _unitsController;
  final TenantsController _tenantsController;
  final ContractsController _contractsController;
  final PaymentsController _paymentsController;

  int get totalProperties => _propertiesController.properties.length;

  int get totalUnits => _unitsController.units.length;

  int get occupiedUnits =>
      _unitsController.units.where((Unit unit) => unit.isRented).length;

  int get availableUnits =>
      _unitsController.units.where((Unit unit) => unit.isAvailable).length;

  double get occupancyRate =>
      totalUnits == 0 ? 0.0 : occupiedUnits / totalUnits;

  int get totalTenants => _tenantsController.tenants.length;

  int get activeContracts => _contractsController.contracts
      .where((Contract contract) => contract.isActive)
      .length;

  double get totalCollected => _paymentsController.totalCollected;

  double get totalPendingPayments => _paymentsController.totalPending;

  int get pendingPaymentsCount => _paymentsController.partialPaymentsCount;

  List<Payment> get partialPayments => _paymentsController.partialPayments;

  List<Payment> get recentPayments =>
      _paymentsController.payments.take(5).toList();

  String contractLabelFor(String contractId) =>
      _paymentsController.contractLabelFor(contractId);
}
