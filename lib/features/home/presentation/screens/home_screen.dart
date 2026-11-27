import 'package:ejari/features/home/presentation/controllers/home_controller.dart';
import 'package:ejari/features/home/presentation/screens/contracts/contracts_tab.dart';
import 'package:ejari/features/home/presentation/screens/dashboard/dashboard_tab.dart';
import 'package:ejari/features/home/presentation/screens/payments/payments_tab.dart';
import 'package:ejari/features/home/presentation/screens/properties/properties_tab.dart';
import 'package:ejari/features/home/presentation/screens/settings/settings_tab.dart';
import 'package:ejari/features/home/presentation/screens/tenants/tenants_tab.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Main application shell hosting all 6 tabs via [BottomNavigationBar]:
/// Home (Dashboard), Properties, Tenants, Contracts, Payments, and Settings.
class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  static const List<Widget> _tabs = <Widget>[
    DashboardTab(),
    PropertiesTab(),
    TenantsTab(),
    ContractsTab(),
    PaymentsTab(),
    SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: _tabs,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 11,
          unselectedFontSize: 10,
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: const Icon(Icons.dashboard_outlined),
              activeIcon: const Icon(Icons.dashboard_rounded),
              label: 'home'.tr,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.apartment_outlined),
              activeIcon: const Icon(Icons.apartment_rounded),
              label: 'properties'.tr,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.people_outline_rounded),
              activeIcon: const Icon(Icons.people_rounded),
              label: 'tenants'.tr,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.description_outlined),
              activeIcon: const Icon(Icons.description_rounded),
              label: 'contracts'.tr,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.payments_outlined),
              activeIcon: const Icon(Icons.payments_rounded),
              label: 'payments'.tr,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              activeIcon: const Icon(Icons.settings_rounded),
              label: 'settings'.tr,
            ),
          ],
        ),
      ),
    );
  }
}
