import 'package:ejari/features/home/data/models/payment_model.dart';
import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/domain/entities/service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Payment partial and advance logic', () {
    test('calculates remaining balance for partial payment', () {
      final Payment payment = Payment.create(
        id: 'p1',
        contractId: 'c1',
        amountPaid: 600,
        totalAmountDue: 1000,
        paymentDate: DateTime(2026, 11, 1),
        paymentMethod: Payment.methodCash,
        paymentType: Payment.typeRent,
      );

      expect(payment.remainingBalance, 400.0);
      expect(payment.status, PaymentStatus.partial);
      expect(payment.isPartial, isTrue);
      expect(payment.pendingAmount, 400.0);
      expect(payment.advanceCredit, 0.0);
    });

    test('identifies paid in full when remaining balance is zero', () {
      final Payment payment = Payment.create(
        id: 'p2',
        contractId: 'c1',
        amountPaid: 1000,
        totalAmountDue: 1000,
        paymentDate: DateTime(2026, 11, 1),
        paymentMethod: Payment.methodEWallet,
        referenceNumber: 'EW-9921',
        paymentType: Payment.typeRent,
      );

      expect(payment.remainingBalance, 0.0);
      expect(payment.status, PaymentStatus.paid);
      expect(payment.isPaid, isTrue);
      expect(payment.isSettled, isTrue);
    });

    test('identifies advance payment when amountPaid exceeds totalAmountDue', () {
      final Payment payment = Payment.create(
        id: 'p3',
        contractId: 'c1',
        amountPaid: 1500,
        totalAmountDue: 1000,
        paymentDate: DateTime(2026, 10, 25),
        paymentMethod: Payment.methodEWallet,
        paymentType: Payment.typeRent,
      );

      expect(payment.remainingBalance, -500.0);
      expect(payment.status, PaymentStatus.advance);
      expect(payment.isAdvance, isTrue);
      expect(payment.pendingAmount, 0.0);
      expect(payment.advanceCredit, 500.0);
      expect(payment.isPaidBeforeDueDate(DateTime(2026, 11, 1)), isTrue);
    });

    test('PaymentModel round-trips via toMap / fromMap / toEntity', () {
      final Payment original = Payment.create(
        id: 'p4',
        contractId: 'c1',
        amountPaid: 750.5,
        totalAmountDue: 1000,
        paymentDate: DateTime(2026, 11, 5),
        paymentMethod: Payment.methodEWallet,
        referenceNumber: 'REF-100',
        paymentType: Payment.typeService,
      );

      final PaymentModel model = PaymentModel.fromEntity(original);
      final Payment restored = PaymentModel.fromMap(model.toMap()).toEntity();
      expect(restored, equals(original));
    });
  });

  group('Service & Contract domain rules', () {
    test('distinguishes fixed-in-rent vs separate metered services', () {
      const Service fixedService = Service(
        id: 's1',
        unitId: 'u1',
        name: 'Security',
        calculationType: Service.calculationFixed,
        isIncludedInRent: true,
      );
      const Service meteredService = Service(
        id: 's2',
        unitId: 'u1',
        name: 'Electricity',
        calculationType: Service.calculationMetered,
        isIncludedInRent: false,
      );

      expect(fixedService.isFixedIncludedInRent, isTrue);
      expect(meteredService.isSeparateMeteredBill, isTrue);
    });

    test('computes contract active and expired states by calendar day', () {
      final Contract contract = Contract(
        id: 'c1',
        tenantId: 't1',
        unitId: 'u1',
        createdAt: DateTime(2026, 1, 1),
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 31),
        rentAmount: 2000,
        insuranceAmount: 1000,
        dueDate: 1,
      );

      expect(contract.isActiveOn(DateTime(2026, 6, 15)), isTrue);
      expect(contract.isExpiredOn(DateTime(2027, 1, 1)), isTrue);
      expect(contract.isUpcomingOn(DateTime(2025, 12, 31)), isTrue);
    });
  });
}
