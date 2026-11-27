import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Owns the local Hive database: initialization, schema versioning, box access,
/// generic CRUD helpers, and app settings (PIN, theme mode, locale).
///
/// Register once before `runApp`:
/// ```dart
/// await Get.putAsync(
///   () => HiveService().init(registerAdapters: () { /* adapters */ }),
///   permanent: true,
/// );
/// ```
class HiveService extends GetxService {
  // Entity box names (6-model schema).
  static const String propertiesBox = 'properties';
  static const String unitsBox = 'units';
  static const String tenantsBox = 'tenants';
  static const String servicesBox = 'services';
  static const String contractsBox = 'contracts';
  static const String paymentsBox = 'payments';

  /// All domain entity boxes opened at startup.
  static const List<String> entityBoxes = <String>[
    propertiesBox,
    unitsBox,
    tenantsBox,
    servicesBox,
    contractsBox,
    paymentsBox,
  ];

  // App-level key/value settings box.
  static const String settingsBox = 'settings';

  // Settings keys.
  static const String pinKey = 'pin';
  static const String pinDisabledKey = 'pinDisabled';
  static const String isDarkModeKey = 'isDarkMode';
  static const String localeKey = 'locale';
  static const String schemaVersionKey = 'schemaVersion';

  /// Schema version 2 corresponds to the 6-model architecture (typeIds 0–5).
  static const int currentSchemaVersion = 2;

  // Defaults.
  static const String defaultLocaleCode = 'ar';
  static const bool defaultIsDarkMode = false;

  /// Initializes Hive, registers type adapters through [registerAdapters]
  /// (called before any box is opened), performs schema migration if needed,
  /// and opens every application box.
  Future<HiveService> init({void Function()? registerAdapters}) async {
    await Hive.initFlutter();
    registerAdapters?.call();

    // Open settings first (stores primitive types only) so schema migration can
    // run before opening typed entity boxes.
    final Box<dynamic> settings = await Hive.openBox<dynamic>(settingsBox);
    await _migrateSchemaIfNeeded(settings);

    await Future.wait<Box<dynamic>>(
      entityBoxes.map((String name) => Hive.openBox<dynamic>(name)),
    );
    return this;
  }

  /// Clears legacy entity boxes when upgrading from an incompatible schema
  /// version while preserving user settings (PIN, theme, locale).
  Future<void> _migrateSchemaIfNeeded(Box<dynamic> settings) async {
    final Object? stored = settings.get(schemaVersionKey);
    if (stored is int && stored == currentSchemaVersion) return;

    for (final String boxName in entityBoxes) {
      if (await Hive.boxExists(boxName)) {
        await Hive.deleteBoxFromDisk(boxName);
      }
    }
    await settings.put(schemaVersionKey, currentSchemaVersion);
  }

  @override
  void onClose() {
    Hive.close();
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // Generic CRUD helpers
  // ---------------------------------------------------------------------------

  /// Returns an already opened box.
  Box<dynamic> box(String boxName) => Hive.box<dynamic>(boxName);

  /// Returns every value of type [T] stored in [boxName].
  List<T> getAll<T>(String boxName) =>
      box(boxName).values.whereType<T>().toList();

  /// Returns the value stored under [id], or `null` if missing or not a [T].
  T? getById<T>(String boxName, String id) {
    final Object? value = box(boxName).get(id);
    return value is T ? value : null;
  }

  /// Inserts or replaces [value] under [id].
  Future<void> put(String boxName, String id, Object value) =>
      box(boxName).put(id, value);

  /// Deletes the value stored under [id].
  Future<void> delete(String boxName, String id) => box(boxName).delete(id);

  /// Deletes all values stored under [ids].
  Future<void> deleteAll(String boxName, Iterable<String> ids) =>
      box(boxName).deleteAll(ids);

  /// Removes every value from [boxName] and returns the number removed.
  Future<int> clear(String boxName) => box(boxName).clear();

  // ---------------------------------------------------------------------------
  // Settings: PIN
  // ---------------------------------------------------------------------------

  Box<dynamic> get _settings => box(settingsBox);

  String? getPin() {
    final Object? value = _settings.get(pinKey);
    return value is String && value.isNotEmpty ? value : null;
  }

  bool get hasPin => getPin() != null;

  /// `true` only when the landlord explicitly removed the PIN in Settings.
  bool get isPinDisabled {
    final Object? value = _settings.get(pinDisabledKey);
    return value is bool ? value : false;
  }

  bool verifyPin(String pin) => getPin() == pin;

  Future<void> savePin(String pin) async {
    await _settings.put(pinKey, pin);
    await _settings.put(pinDisabledKey, false);
  }

  Future<void> deletePin() async {
    await _settings.delete(pinKey);
    await _settings.put(pinDisabledKey, true);
  }

  // ---------------------------------------------------------------------------
  // Settings: theme mode
  // ---------------------------------------------------------------------------

  bool getIsDarkMode() {
    final Object? value = _settings.get(isDarkModeKey);
    return value is bool ? value : defaultIsDarkMode;
  }

  Future<void> saveIsDarkMode(bool isDarkMode) =>
      _settings.put(isDarkModeKey, isDarkMode);

  // ---------------------------------------------------------------------------
  // Settings: locale
  // ---------------------------------------------------------------------------

  String getLocaleCode() {
    final Object? value = _settings.get(localeKey);
    return value is String && value.isNotEmpty ? value : defaultLocaleCode;
  }

  Future<void> saveLocaleCode(String languageCode) =>
      _settings.put(localeKey, languageCode);
}
