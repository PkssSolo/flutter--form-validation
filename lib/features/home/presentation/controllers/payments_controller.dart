import 'package:ejari/core/utils/app_snackbar.dart';
import 'package:ejari/core/utils/id_generator.dart';
import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/domain/usecases/payment/add_payment.dart';
import 'package:ejari/features/home/domain/usecases/payment/delete_payment.dart';
import 'package:ejari/features/home/domain/usecases/payment/get_payments.dart';
import 'package:ejari/features/home/domain/usecases/payment/update_payment.dart';
import 'package:ejari/features/home/presentation/controllers/contracts_controller.dart';
import 'package:get/get.dart';

/// Manages [Payment] list state, filtering, partial & advance balance
/// calculations, and CRUD actions.
class PaymentsController extends GetxController {
  PaymentsController(
    this._getPayments,
    this._addPayment,
    this._updatePayment,
    this._deletePayment,
    this._contractsController,
  );

  final GetPayments _getPayments;
  final AddPayment _addPayment;
  final UpdatePayment _updatePayment;
  final DeletePayment _deletePayment;
  final ContractsController _contractsController;

  static const String filterAll = 'all';

  final RxList<Payment> payments = <Payment>[].obs;
  final RxBool isLoading = false.obs;
  final RxString statusFilter = filterAll.obs;
  final RxString typeFilter = filterAll.obs;

  @override
  void onInit() {
    super.onInit();
    loadPayments();
  }

  List<Payment> get filteredPayments {
    final String status = statusFilter.value;
    final String type = typeFilter.value;

    return payments.where((Payment payment) {
      if (status != filterAll && payment.statusCode != status) return false;
      if (type != filterAll && payment.paymentType != type) return false;
      return true;
    }).toList();
  }

  /// Total cash & e-wallet inflows collected across all payments.
  double get totalCollected => payments.fold<double>(
        0.0,
        (double sum, Payment p) => sum + p.amountPaid,
      );

  /// Total outstanding balance from partial payments (`remainingBalance > 0`).
  double get totalPending => payments.fold<double>(
        0.0,
        (double sum, Payment p) => sum + p.pendingAmount,
      );

  /// Total advance credit from overpaid/advance payments (`remainingBalance < 0`).
  double get totalAdvanceCredit => payments.fold<double>(
        0.0,
        (double sum, Payment p) => sum + p.advanceCredit,
      );

  List<Payment> get partialPayments =>
      payments.where((Payment p) => p.isPartial).toList();

  int get partialPaymentsCount => partialPayments.length;

  /// Computes `totalAmountDue - amountPaid` for live preview in forms.
  double calculateRemaining({
    required double totalAmountDue,
    required double amountPaid,
  }) =>
      Payment.calculateRemainingBalance(
        totalAmountDue: totalAmountDue,
        amountPaid: amountPaid,
      );

  String contractLabelFor(String contractId) {
    final Contract? contract = _contractsController.findById(contractId);
    if (contract == null) return 'unknown_contract'.tr;
    return _contractsController.contractDisplayLabel(contract);
  }

  Future<void> loadPayments() async {
    isLoading.value = true;
    try {
      payments.assignAll(await _getPayments());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addPayment({
    required String contractId,
    required double amountPaid,
    required double totalAmountDue,
    required DateTime paymentDate,
    required String paymentMethod,
    String? referenceNumber,
    required String paymentType,
  }) async {
    try {
      final String? cleanedRef =
          referenceNumber != null && referenceNumber.trim().isNotEmpty
              ? referenceNumber.trim()
              : null;
      final Payment payment = Payment.create(
        id: IdGenerator.generate(),
        contractId: contractId,
        amountPaid: amountPaid,
        totalAmountDue: totalAmountDue,
        paymentDate: paymentDate,
        paymentMethod: paymentMethod,
        referenceNumber: cleanedRef,
        paymentType: paymentType,
      );
      await _addPayment(payment);
      await loadPayments();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<bool> updatePayment(Payment payment) async {
    try {
      await _updatePayment(payment.withCalculatedBalance());
      await loadPayments();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<void> deletePayment(String id) async {
    try {
      await _deletePayment(id);
      await loadPayments();
      AppSnackbar.success('deleted_successfully');
    } catch (_) {
      AppSnackbar.error('operation_failed');
    }
  }
}
