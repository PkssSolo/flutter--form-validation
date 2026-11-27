# AGENTS.md — إيجاري (Ejari)

Project rules for every AI agent and contributor. These rules are **mandatory**.

## 0. Product Scope
- Ejari is a **100% offline** Flutter app for **Landlords only** (`Tenant` is a stored data record managed by the landlord; tenants never use the app).
- Core domains: **Properties**, **Units**, **Tenants**, **Services**, **Contracts**, **Payments**, plus app-level **PIN**, **Theme**, **Locale**.

## 1. Tech Stack (Non-negotiable)
| Concern             | Choice                                                                  |
|---------------------|-------------------------------------------------------------------------|
| Framework           | Flutter (stable), Dart 3, null-safety                                   |
| State / DI / Routes | **GetX** (`GetxService` for permanent services; `GetxController`, `Bindings`, `Obx`, `GetPage` for UI) |
| Local DB            | **Hive** + `hive_flutter` (no network, no backend)                      |
| Localization        | GetX `Translations` — Arabic (RTL, default) & English (LTR)             |
| Theme               | Light & Dark, preference persisted in Hive                              |

- Do **not** add other state-management libraries (no Provider, Bloc, Riverpod).
- Do **not** add networking packages (no http, dio, firebase).
- New dependencies require explicit user approval.

## 2. Architecture — Clean Architecture
Dependency direction: `presentation → domain ← data`. **Domain depends on nothing** (pure Dart only — no Flutter, no GetX, no Hive).

- **domain/**:
  - `entities/`: pure Dart immutable domain classes (`const` constructors, `copyWith`, value equality, domain calculation helpers).
  - `repositories/`: abstract `interface` contracts.
  - `usecases/`: single-responsibility classes with one public `call()` method each.
- **data/**:
  - `models/`: Hive models extending their domain entity, with `fromEntity()`, `toEntity()`, `fromMap()`, and `toMap()`.
  - `adapters/`: hand-written Hive `TypeAdapter`s (no `build_runner`).
  - `repositories/`: Hive-backed implementations of domain repository interfaces via `HiveService`.
- **presentation/**:
  - `controllers/`: `GetxController` classes — call domain usecases only, never access Hive directly.
  - `bindings/`: register dependencies with `Get.lazyPut`.
  - `screens/` (+ `widgets/`): reactive UI using `Obx` / `GetX` widgets. No `setState` for business state.
- **Permanent services (`GetxService`)**: `HiveService`, `ThemeService`, and `LocaleService` extend `GetxService` and stay alive permanently. Use `GetxController` strictly for UI logic.

## 3. Folder Structure (EXACT — DO NOT DEVIATE)
```
lib/
├── main.dart
├── core/
│   ├── constants/           (AppColors, AppOptions)
│   ├── theme/               (AppTheme)
│   ├── locale/              (AppTranslations)
│   └── utils/               (HiveService, ThemeService, LocaleService, IdGenerator, AppFormatters, AppValidators, AppSnackbar)
├── routes/                  (AppRoutes, AppPages)
└── features/
    ├── splash/
    │   └── presentation/
    │       ├── controllers/
    │       ├── bindings/
    │       └── screens/
    ├── pin/
    │   └── presentation/
    │       ├── controllers/
    │       ├── bindings/
    │       └── screens/
    └── home/
        ├── data/
        │   ├── adapters/    (6 hand-written Hive TypeAdapters: typeIds 0–5)
        │   ├── models/      (PropertyModel, UnitModel, TenantModel, ServiceModel, ContractModel, PaymentModel)
        │   └── repositories/(6 Hive repository implementations)
        ├── domain/
        │   ├── entities/    (Property, Unit, Tenant, Service, Contract, Payment)
        │   ├── repositories/(6 abstract repository interfaces)
        │   └── usecases/    (subfolders: property/, unit/, tenant/, service/, contract/, payment/)
        └── presentation/
            ├── controllers/ (Home/Dashboard, Properties, Units, Services, Tenants, Contracts, Payments, Settings)
            ├── bindings/
            └── screens/     (Home Dashboard, Properties → Units → Services, Tenants, Contracts, Payments, Settings)
```
- All Property / Unit / Tenant / Service / Contract / Payment logic lives **inside `features/home/`**.
- Core services (`HiveService`, `ThemeService`, `LocaleService`) live in `lib/core/utils/`. `AppColors` & `AppOptions` live in `lib/core/constants/`, `AppTheme` in `lib/core/theme/`, `AppTranslations` in `lib/core/locale/`.
- Subfolders inside the listed folders are allowed (e.g., `screens/widgets/`), but no new top-level folders.

## 4. Data Models (Hive — 6-Model Schema)
Adapters are **hand-written** `TypeAdapter`s (no `build_runner`) with fixed, never-reused `typeId`s (0–5):

| typeId | Model           | Box name     | Schema & Foreign Keys |
|--------|-----------------|--------------|-----------------------|
| 0      | `PropertyModel` | `properties` | `id`, `name`, `type` (`commercial`/`residential`), `description`, `status` (`available`/`rented`), `zoneId`, `createdAt` |
| 1      | `UnitModel`     | `units`      | `id`, `propertyId` (FK → Property), `name`, `standard` (`standard`/`vip`), `status` (`available`/`rented`) |
| 2      | `TenantModel`   | `tenants`    | `id`, `name`, `phone`, `familyCount`, `job`, `guarantees` |
| 3      | `ServiceModel`  | `services`   | `id`, `unitId` (FK → Unit), `name`, `calculationType` (`fixed`/`metered`), `isIncludedInRent` |
| 4      | `ContractModel` | `contracts`  | `id`, `tenantId` (FK → Tenant), `unitId` (FK → Unit), `createdAt`, `startDate`, `endDate`, `rentAmount`, `insuranceAmount`, `witnesses`, `specialConditions`, `dueDate` (1–31) |
| 5      | `PaymentModel`  | `payments`   | `id`, `contractId` (FK → Contract), `amountPaid`, `totalAmountDue`, `remainingBalance`, `paymentDate`, `paymentMethod` (`cash`/`e_wallet`), `referenceNumber`, `paymentType` (`rent`/`deposit`/`service`) |
| —      | settings (`pin`, `isDarkMode`, `locale`, `schemaVersion`) | `settings` | Primitive key/value app preferences |

- Field indices in adapters are **append-only**; never reorder or reuse field indices.
- IDs are `String`, generated locally via `IdGenerator` in `core/utils/`.
- Relationships:
  - `Property` (1) → (N) `Unit`
  - `Unit` (1) → (N) `Service`
  - `Unit` (1) → (N) `Contract`
  - `Tenant` (1) → (N) `Contract`
  - `Contract` (1) → (N) `Payment`

## 5. Business Logic & Referential Integrity
- **Payments (Partial & Advance):**
  - Always calculate `remainingBalance = totalAmountDue - amountPaid` (rounded to 2 decimals) in domain logic (`Payment.calculateRemainingBalance` / `withCalculatedBalance()`).
  - `remainingBalance > 0` → **Partial Payment** (`pendingAmount = remainingBalance`).
  - `remainingBalance == 0` → **Paid in Full**.
  - `remainingBalance < 0` → **Advance Payment / Credit** (`advanceCredit = -remainingBalance`, `pendingAmount = 0`). Advance payments paid prior to a due date are also supported (`isPaidBeforeDueDate`).
- **Services (Fixed vs. Metered):**
  - Each unit service defines `calculationType` (`fixed` or `metered`) and `isIncludedInRent` (`bool`) so the landlord chooses whether a service is a fixed monthly amount included/added to rent or a separate metered bill.
- **Occupancy Status Synchronization:**
  - Creating, updating, or deleting a `Contract` automatically synchronizes the linked `Unit.status` (`rented` while it has any active or upcoming non-expired contract; `available` otherwise) and parent `Property.status` (`rented` when all units are rented; `available` when at least one unit is available).
  - Adding, updating, or deleting a `Unit` also synchronizes its parent `Property.status`.
- **Cascade Deletions (always confirm with user in UI before executing):**
  - Deleting a **Property** deletes its **Units**, their **Services**, their **Contracts**, and those contracts' **Payments**.
  - Deleting a **Unit** deletes its **Services**, its **Contracts**, and those contracts' **Payments**, then syncs parent `Property.status`.
  - Deleting a **Tenant** deletes their **Contracts** and those contracts' **Payments**, then syncs affected `Unit.status` and `Property.status`.
  - Deleting a **Contract** deletes its **Payments**, then syncs linked `Unit.status` and `Property.status`.

## 6. Services (`GetxService`)
- **HiveService (`GetxService`):** `init(registerAdapters: ...)` runs before `runApp`; opens `settings` first to verify `schemaVersion` (safely resetting incompatible legacy entity boxes on schema upgrades while preserving `pin`, `isDarkMode`, `locale`), registers all 6 adapters via callback, opens all 6 entity boxes, and exposes generic CRUD helpers.
- **ThemeService (`GetxService`):** reads/writes `isDarkMode` in `settings` box; uses `Get.changeThemeMode`.
- **LocaleService (`GetxService`):** reads/writes `locale` (`ar` / `en`); uses `Get.updateLocale`. Arabic is default.
- Services are registered with `Get.put(..., permanent: true)` / `Get.putAsync(..., permanent: true)` in `main.dart`.

## 7. App Flow & UI Tabs
- **Startup Flow:** `Splash → (PIN exists ? Pin(verify) : Pin(create)) → Home`. Settings opens `Pin(change)` (`PinMode` passed via `Get.arguments`).
- **Home Tabs:**
  1. **Home Tab (Dashboard):** Summary KPIs (Total Properties, Occupied Units, Pending Payments).
  2. **Properties Tab:** List Properties → tap Property to view/manage **Units** → tap Unit to view/manage **Services**.
  3. **Tenants Tab:** List Tenants, Add/Edit/Delete Tenant.
  4. **Contracts Tab:** Create/Edit/Delete Contract (Select Tenant + Select Unit + Start/End Dates + Rent Amount + Insurance Deposit + Due Date + Witnesses + Special Conditions).
  5. **Payments Tab:** Record/Edit/Delete Payment (Select Contract → Total Due & Amount Paid → auto-calculate Remaining Balance). List all payments with status badges (`Paid` / `Partial` / `Advance`).
  6. **Settings Tab:** Theme, Language, PIN.

## 8. Localization Rules
- **No hard-coded user-facing strings.** Use translation keys: `'properties'.tr`.
- Keys are defined in `core/locale/app_translations.dart` (`ar` and `en` maps); every key must exist in both maps.
- Use directional-aware widgets: `EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end` (never `left`/`right`).
- Include `flutter_localizations` delegates so Material widgets (date pickers, etc.) render correctly in Arabic.

## 9. Theme Rules
- All colors come from `core/constants/app_colors.dart` (`AppColors`); themes from `core/theme/app_theme.dart` (`AppTheme.lightTheme`, `AppTheme.darkTheme`). No inline hex colors in screens.
- Use Material 3.

## 10. Routing
- Route names in `routes/app_routes.dart`, pages in `routes/app_pages.dart` (`GetPage` + `binding`).

## 11. Code Quality
- Follow `flutter_lints`; zero analyzer warnings.
- `const` constructors wherever possible; small, composable widgets.
- Form validation on every input form (required fields, numeric amounts, `endDate > startDate`, `dueDate` 1–31, `familyCount >= 0`, PIN = 4 digits).
- Files: `snake_case.dart`; one public class per file (except small private widgets or tightly-coupled enums).
- Never leave TODOs or placeholder code in delivered files.

## 12. Workflow
- Generate code **step by step**, only when the user instructs to proceed.
- Do not regenerate or overwrite unrelated files.
