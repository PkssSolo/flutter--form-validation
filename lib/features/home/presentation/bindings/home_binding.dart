import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/core/utils/locale_service.dart';
import 'package:ejari/core/utils/theme_service.dart';
import 'package:ejari/features/home/data/repositories/contract_repository_impl.dart';
import 'package:ejari/features/home/data/repositories/payment_repository_impl.dart';
import 'package:ejari/features/home/data/repositories/property_repository_impl.dart';
import 'package:ejari/features/home/data/repositories/service_repository_impl.dart';
import 'package:ejari/features/home/data/repositories/tenant_repository_impl.dart';
import 'package:ejari/features/home/data/repositories/unit_repository_impl.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';
import 'package:ejari/features/home/domain/repositories/payment_repository.dart';
import 'package:ejari/features/home/domain/repositories/property_repository.dart';
import 'package:ejari/features/home/domain/repositories/service_repository.dart';
import 'package:ejari/features/home/domain/repositories/tenant_repository.dart';
import 'package:ejari/features/home/domain/repositories/unit_repository.dart';
import 'package:ejari/features/home/domain/usecases/contract/add_contract.dart';
import 'package:ejari/features/home/domain/usecases/contract/delete_contract.dart';
import 'package:ejari/features/home/domain/usecases/contract/get_contracts.dart';
import 'package:ejari/features/home/domain/usecases/contract/get_contracts_by_tenant.dart';
import 'package:ejari/features/home/domain/usecases/contract/get_contracts_by_unit.dart';
import 'package:ejari/features/home/domain/usecases/contract/update_contract.dart';
import 'package:ejari/features/home/domain/usecases/payment/add_payment.dart';
import 'package:ejari/features/home/domain/usecases/payment/delete_payment.dart';
import 'package:ejari/features/home/domain/usecases/payment/get_payments.dart';
import 'package:ejari/features/home/domain/usecases/payment/get_payments_by_contract.dart';
import 'package:ejari/features/home/domain/usecases/payment/update_payment.dart';
import 'package:ejari/features/home/domain/usecases/property/add_property.dart';
import 'package:ejari/features/home/domain/usecases/property/delete_property.dart';
import 'package:ejari/features/home/domain/usecases/property/get_properties.dart';
import 'package:ejari/features/home/domain/usecases/property/sync_property_occupancy.dart';
import 'package:ejari/features/home/domain/usecases/property/update_property.dart';
import 'package:ejari/features/home/domain/usecases/service/add_service.dart';
import 'package:ejari/features/home/domain/usecases/service/delete_service.dart';
import 'package:ejari/features/home/domain/usecases/service/get_services.dart';
import 'package:ejari/features/home/domain/usecases/service/get_services_by_unit.dart';
import 'package:ejari/features/home/domain/usecases/service/update_service.dart';
import 'package:ejari/features/home/domain/usecases/tenant/add_tenant.dart';
import 'package:ejari/features/home/domain/usecases/tenant/delete_tenant.dart';
import 'package:ejari/features/home/domain/usecases/tenant/get_tenants.dart';
import 'package:ejari/features/home/domain/usecases/tenant/update_tenant.dart';
import 'package:ejari/features/home/domain/usecases/unit/add_unit.dart';
import 'package:ejari/features/home/domain/usecases/unit/delete_unit.dart';
import 'package:ejari/features/home/domain/usecases/unit/get_units.dart';
import 'package:ejari/features/home/domain/usecases/unit/get_units_by_property.dart';
import 'package:ejari/features/home/domain/usecases/unit/sync_unit_occupancy.dart';
import 'package:ejari/features/home/domain/usecases/unit/update_unit.dart';
import 'package:ejari/features/home/presentation/controllers/contracts_controller.dart';
import 'package:ejari/features/home/presentation/controllers/dashboard_controller.dart';
import 'package:ejari/features/home/presentation/controllers/home_controller.dart';
import 'package:ejari/features/home/presentation/controllers/payments_controller.dart';
import 'package:ejari/features/home/presentation/controllers/properties_controller.dart';
import 'package:ejari/features/home/presentation/controllers/services_controller.dart';
import 'package:ejari/features/home/presentation/controllers/settings_controller.dart';
import 'package:ejari/features/home/presentation/controllers/tenants_controller.dart';
import 'package:ejari/features/home/presentation/controllers/units_controller.dart';
import 'package:get/get.dart';

/// Wires all 6 repositories, domain use cases, and Home feature controllers
/// into GetX DI using `Get.lazyPut`.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // -------------------------------------------------------------------------
    // Repositories (Data layer -> Domain interfaces)
    // -------------------------------------------------------------------------
    Get.lazyPut<PropertyRepository>(
      () => PropertyRepositoryImpl(Get.find<HiveService>()),
      fenix: true,
    );
    Get.lazyPut<UnitRepository>(
      () => UnitRepositoryImpl(Get.find<HiveService>()),
      fenix: true,
    );
    Get.lazyPut<TenantRepository>(
      () => TenantRepositoryImpl(Get.find<HiveService>()),
      fenix: true,
    );
    Get.lazyPut<ServiceRepository>(
      () => ServiceRepositoryImpl(Get.find<HiveService>()),
      fenix: true,
    );
    Get.lazyPut<ContractRepository>(
      () => ContractRepositoryImpl(Get.find<HiveService>()),
      fenix: true,
    );
    Get.lazyPut<PaymentRepository>(
      () => PaymentRepositoryImpl(Get.find<HiveService>()),
      fenix: true,
    );

    // -------------------------------------------------------------------------
    // Occupancy Sync Use Cases
    // -------------------------------------------------------------------------
    Get.lazyPut<SyncPropertyOccupancy>(
      () => SyncPropertyOccupancy(
        Get.find<PropertyRepository>(),
        Get.find<UnitRepository>(),
      ),
      fenix: true,
    );
    Get.lazyPut<SyncUnitOccupancy>(
      () => SyncUnitOccupancy(
        Get.find<UnitRepository>(),
        Get.find<ContractRepository>(),
        Get.find<SyncPropertyOccupancy>(),
      ),
      fenix: true,
    );

    // -------------------------------------------------------------------------
    // Property Use Cases
    // -------------------------------------------------------------------------
    Get.lazyPut<GetProperties>(
      () => GetProperties(Get.find<PropertyRepository>()),
      fenix: true,
    );
    Get.lazyPut<AddProperty>(
      () => AddProperty(Get.find<PropertyRepository>()),
      fenix: true,
    );
    Get.lazyPut<UpdateProperty>(
      () => UpdateProperty(Get.find<PropertyRepository>()),
      fenix: true,
    );
    Get.lazyPut<DeleteProperty>(
      () => DeleteProperty(
        Get.find<PropertyRepository>(),
        Get.find<UnitRepository>(),
        Get.find<ServiceRepository>(),
        Get.find<ContractRepository>(),
        Get.find<PaymentRepository>(),
      ),
      fenix: true,
    );

    // -------------------------------------------------------------------------
    // Unit Use Cases
    // -------------------------------------------------------------------------
    Get.lazyPut<GetUnits>(
      () => GetUnits(Get.find<UnitRepository>()),
      fenix: true,
    );
    Get.lazyPut<GetUnitsByProperty>(
      () => GetUnitsByProperty(Get.find<UnitRepository>()),
      fenix: true,
    );
    Get.lazyPut<AddUnit>(
      () => AddUnit(
        Get.find<UnitRepository>(),
        Get.find<SyncPropertyOccupancy>(),
      ),
      fenix: true,
    );
    Get.lazyPut<UpdateUnit>(
      () => UpdateUnit(
        Get.find<UnitRepository>(),
        Get.find<SyncPropertyOccupancy>(),
      ),
      fenix: true,
    );
    Get.lazyPut<DeleteUnit>(
      () => DeleteUnit(
        Get.find<UnitRepository>(),
        Get.find<ServiceRepository>(),
        Get.find<ContractRepository>(),
        Get.find<PaymentRepository>(),
        Get.find<SyncPropertyOccupancy>(),
      ),
      fenix: true,
    );

    // -------------------------------------------------------------------------
    // Tenant Use Cases
    // -------------------------------------------------------------------------
    Get.lazyPut<GetTenants>(
      () => GetTenants(Get.find<TenantRepository>()),
      fenix: true,
    );
    Get.lazyPut<AddTenant>(
      () => AddTenant(Get.find<TenantRepository>()),
      fenix: true,
    );
    Get.lazyPut<UpdateTenant>(
      () => UpdateTenant(Get.find<TenantRepository>()),
      fenix: true,
    );
    Get.lazyPut<DeleteTenant>(
      () => DeleteTenant(
        Get.find<TenantRepository>(),
        Get.find<ContractRepository>(),
        Get.find<PaymentRepository>(),
        Get.find<SyncUnitOccupancy>(),
      ),
      fenix: true,
    );

    // -------------------------------------------------------------------------
    // Service Use Cases
    // -------------------------------------------------------------------------
    Get.lazyPut<GetServices>(
      () => GetServices(Get.find<ServiceRepository>()),
      fenix: true,
    );
    Get.lazyPut<GetServicesByUnit>(
      () => GetServicesByUnit(Get.find<ServiceRepository>()),
      fenix: true,
    );
    Get.lazyPut<AddService>(
      () => AddService(Get.find<ServiceRepository>()),
      fenix: true,
    );
    Get.lazyPut<UpdateService>(
      () => UpdateService(Get.find<ServiceRepository>()),
      fenix: true,
    );
    Get.lazyPut<DeleteService>(
      () => DeleteService(Get.find<ServiceRepository>()),
      fenix: true,
    );

    // -------------------------------------------------------------------------
    // Contract Use Cases
    // -------------------------------------------------------------------------
    Get.lazyPut<GetContracts>(
      () => GetContracts(Get.find<ContractRepository>()),
      fenix: true,
    );
    Get.lazyPut<GetContractsByUnit>(
      () => GetContractsByUnit(Get.find<ContractRepository>()),
      fenix: true,
    );
    Get.lazyPut<GetContractsByTenant>(
      () => GetContractsByTenant(Get.find<ContractRepository>()),
      fenix: true,
    );
    Get.lazyPut<AddContract>(
      () => AddContract(
        Get.find<ContractRepository>(),
        Get.find<SyncUnitOccupancy>(),
      ),
      fenix: true,
    );
    Get.lazyPut<UpdateContract>(
      () => UpdateContract(
        Get.find<ContractRepository>(),
        Get.find<SyncUnitOccupancy>(),
      ),
      fenix: true,
    );
    Get.lazyPut<DeleteContract>(
      () => DeleteContract(
        Get.find<ContractRepository>(),
        Get.find<PaymentRepository>(),
        Get.find<SyncUnitOccupancy>(),
      ),
      fenix: true,
    );

    // -------------------------------------------------------------------------
    // Payment Use Cases
    // -------------------------------------------------------------------------
    Get.lazyPut<GetPayments>(
      () => GetPayments(Get.find<PaymentRepository>()),
      fenix: true,
    );
    Get.lazyPut<GetPaymentsByContract>(
      () => GetPaymentsByContract(Get.find<PaymentRepository>()),
      fenix: true,
    );
    Get.lazyPut<AddPayment>(
      () => AddPayment(Get.find<PaymentRepository>()),
      fenix: true,
    );
    Get.lazyPut<UpdatePayment>(
      () => UpdatePayment(Get.find<PaymentRepository>()),
      fenix: true,
    );
    Get.lazyPut<DeletePayment>(
      () => DeletePayment(Get.find<PaymentRepository>()),
      fenix: true,
    );

    // -------------------------------------------------------------------------
    // Presentation Controllers
    // -------------------------------------------------------------------------
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<PropertiesController>(
      () => PropertiesController(
        Get.find<GetProperties>(),
        Get.find<AddProperty>(),
        Get.find<UpdateProperty>(),
        Get.find<DeleteProperty>(),
      ),
      fenix: true,
    );
    Get.lazyPut<UnitsController>(
      () => UnitsController(
        Get.find<GetUnits>(),
        Get.find<AddUnit>(),
        Get.find<UpdateUnit>(),
        Get.find<DeleteUnit>(),
      ),
      fenix: true,
    );
    Get.lazyPut<ServicesController>(
      () => ServicesController(
        Get.find<GetServices>(),
        Get.find<AddService>(),
        Get.find<UpdateService>(),
        Get.find<DeleteService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<TenantsController>(
      () => TenantsController(
        Get.find<GetTenants>(),
        Get.find<AddTenant>(),
        Get.find<UpdateTenant>(),
        Get.find<DeleteTenant>(),
      ),
      fenix: true,
    );
    Get.lazyPut<ContractsController>(
      () => ContractsController(
        Get.find<GetContracts>(),
        Get.find<AddContract>(),
        Get.find<UpdateContract>(),
        Get.find<DeleteContract>(),
        Get.find<TenantsController>(),
        Get.find<UnitsController>(),
        Get.find<PropertiesController>(),
      ),
      fenix: true,
    );
    Get.lazyPut<PaymentsController>(
      () => PaymentsController(
        Get.find<GetPayments>(),
        Get.find<AddPayment>(),
        Get.find<UpdatePayment>(),
        Get.find<DeletePayment>(),
        Get.find<ContractsController>(),
      ),
      fenix: true,
    );
    Get.lazyPut<DashboardController>(
      () => DashboardController(
        Get.find<PropertiesController>(),
        Get.find<UnitsController>(),
        Get.find<TenantsController>(),
        Get.find<ContractsController>(),
        Get.find<PaymentsController>(),
      ),
      fenix: true,
    );
    Get.lazyPut<SettingsController>(
      () => SettingsController(
        Get.find<ThemeService>(),
        Get.find<LocaleService>(),
        Get.find<HiveService>(),
      ),
      fenix: true,
    );
  }
}
