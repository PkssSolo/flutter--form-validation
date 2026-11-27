/// Stable codes stored in Hive for enumerated fields, plus the translation
/// key used to display each code.
abstract final class AppOptions {
  static const List<String> propertyTypes = <String>[
    'residential',
    'commercial',
  ];

  static const List<String> occupancyStatuses = <String>[
    'available',
    'rented',
  ];

  static const List<String> unitStandards = <String>[
    'standard',
    'vip',
  ];

  static const List<String> serviceCalculationTypes = <String>[
    'fixed',
    'metered',
  ];

  static const List<String> paymentTypes = <String>[
    'rent',
    'deposit',
    'service',
  ];

  static const List<String> paymentMethods = <String>[
    'cash',
    'e_wallet',
  ];

  static const List<String> paymentStatuses = <String>[
    'paid',
    'partial',
    'advance',
  ];

  static String propertyTypeKey(String code) => 'type_$code';

  static String occupancyStatusKey(String code) => 'status_$code';

  static String unitStandardKey(String code) => 'standard_$code';

  static String serviceCalculationTypeKey(String code) => 'calc_$code';

  static String paymentTypeKey(String code) => 'type_$code';

  static String paymentMethodKey(String code) => 'method_$code';

  static String paymentStatusKey(String code) => 'payment_status_$code';
}
