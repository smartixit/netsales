---
trigger: always_on
description: Mandatory Flutter Clean Architecture (data, domain, presentation), GetX standards, and design system reuse.
---

# Rule: Flutter Architecture, GetX State Management & Clean Architecture Standards

## 1. Feature Clean Architecture Structure
Every feature module under `lib/features/<feature_name>/` must implement the 3-layer Clean Architecture layout:

```text
lib/features/<feature_name>/
├── data/
│   ├── datasources/     # Remote and local API datasources
│   ├── models/          # Data transfer models (fromJson/toJson)
│   └── repositories/    # Repository implementations
│
├── domain/
│   ├── entities/        # Pure business entities
│   ├── repositories/    # Abstract repository interfaces
│   └── usecases/        # Domain use cases encapsulating operations
│
└── presentation/
    ├── screens/         # Responsive screen views
    ├── widgets/         # Feature-specific atomic UI components
    ├── controllers/     # GetxControllers (UI state & use case delegation)
    └── bindings/        # GetX Bindings (dependency registration)
```

## 2. GetX Ecosystem Invariants
- **Exclusive State Management:** GetX is the exclusive state management, dependency injection, and routing ecosystem for NetSales.
  - Controllers must extend `GetxController`.
  - State observation must use `Obx(...)` or `GetBuilder(...)`.
  - Dependency registration must use `Bindings` classes bound to route definitions in `AppPages`.
- **Absolute Prohibitions:**
  - **NO Provider, Riverpod, Bloc, or MobX packages.**
  - **NO `StatefulWidget` or `setState()` in application feature presentation code.** All screens, dialogs, bottom sheets, and widgets must be `StatelessWidget` (or `GetView<T>`), driven exclusively by GetX reactive state (`Rx`, `Obx`).
  - **NO direct HTTP calls in controllers or presentation:** `GetxController` classes must delegate to Domain Use Cases and must NEVER import `ApiService`, `package:http`, or `package:dio`.
- **Domain Layer Purity:** The domain layer (`lib/features/<feature>/domain/`) must remain pure Dart with zero external dependencies (no imports from `data/`, `presentation/`, `GetX`, or `flutter/material.dart`).

## 3. Mandatory Infrastructure & Design System Reuse
Never re-implement components or utilities that already exist in `lib/widgets/` or `lib/core/`:
- **Errors & Notifications:** Display exceptions and API errors exclusively via `CustomSnackbar.show(..., type: SnackType.error)`.
- **Action Overlays:** Mutating actions must use `CustomAnimationOverlay.showLoading()` / `CustomAnimationOverlay.showSuccess()`, always safely closed in `finally { if (CustomAnimationOverlay.isShowing) await CustomAnimationOverlay.hide(); }`.
- **Feed & Shimmer Loading:** Asynchronous loading lists/grids must use `CustomStateView.loading` with `CustomStateSkeleton`; select a responsive layout recipe and preserve loaded content during incremental pagination.
- **Dialogs & Confirmations:** Confirmation dialogs must use `CustomDialog` (`CustomDialog.danger`, `CustomDialog.confirmation`).
- **Sheets:** Modal sheets must use `CustomBottomSheet.show(...)`.
- **Shared Widgets (`lib/widgets/`):**
  - **Badges & Chips (`lib/widgets/badges/`):** `CustomStatusBadge`, `CustomChip`.
  - **Buttons (`lib/widgets/buttons/`):** `CustomButton`, `CustomThemeToggleButton`.
  - **Dialogs (`lib/widgets/dialogs/`):** `CustomDialog`, `CustomAnimationOverlay`, `DialogActionBar`, `DialogBodyContent`, `DialogIconHeader`.
  - **Sheets (`lib/widgets/sheets/`):** `CustomBottomSheet`, `InvoicePrintFormatSheet`.
  - **Inputs (`lib/widgets/inputs/`):** `CustomTextField`, `CustomPasswordField`, `CustomPasswordRequirementItem`, `CustomPhoneField`, `CustomPinField`, `CustomDropdown`, `CustomNumericKeyboard`, `CustomSwitch`, `CustomSwitchListTile`.
  - **Feedback & States (`lib/widgets/feedback/`):** `CustomStateView`, specialized `CustomEmptyState`, `CustomErrorState`, `CustomNotFoundState`, `CustomLoadingIndicatorBar`, `CustomOfflineState`, `CustomOfflineBanner`, `CustomUnauthorized`, `CustomTabPlaceholder`, Adaptive skeleton engine: `CustomStateView.loading`, `CustomStateSkeleton`, and `SkeletonRecipes`; `CustomSkeletonShimmer` is only the low-level animation primitive. Legacy feed/grid/list-tile widgets are removed.
  - **Toasts (`lib/widgets/toasts/`):** `CustomSnackbar`, `CustomToast`.
  - **Pickers (`lib/widgets/pickers/`):** `CustomDatePickerField`, `CustomDatePickerModal`, `CustomFilePicker`, `CustomImagePicker`, `CustomContactPickerIconButton`, `CustomColorPicker`, `CustomPosSelectorField`, `FileCardItem`, `FilePickerDropzone`.
  - **Foundation & Nav (`lib/widgets/foundation/` & `lib/widgets/navigations/`):** `CustomAppScaffold`, `CustomFloatingBottomNavBar`, `DoubleBackExitScope`.
  - **Media & QR (`lib/widgets/media_gallery/`, `images/`, `qr/`):** `MediaGalleryViewer`, `CustomCachedImage`, `CustomQrCode`.
  - **Dividers, Menus & Indicators (`lib/widgets/dividers/`, `menus/`, `indicators/`, `interactions/`):** `CustomLabeledDivider`, `CustomPopupMenu`, `CustomPageIndicator`, `CustomSegmentedBar`, `CustomInteractiveBounce`, `CustomeThemeSwitcher`.
- **Utils (`lib/core/utils/`):** `DateFormatter`, `AmountFormatter`, `TextFormatter`, `FileSizeFormatter`, `FormValidators`, `IdempotencyHelper`, `SystemUiStyleResolver`, `ConnectionFailure`.
- **Core Services (`lib/core/services/`):** `ApiService`, `WorkspaceService`, `SessionService`, `ThemeService`, `StorageService`, `CredentialService`, `AppCryptoService`, `AppCacheService`, `InternetConnectionService`, `PermissionService`, `DeviceService`, `PushNotificationService`, `SmsRetrieverService`, `SoundService`, `ShareService`, `UrlLauncherService`, `FilePickerService`, `FileExportService`, `DatePickerService`, `ContactPickerService`, `QrCodeService`, `PublicSettingsService`, `AppExitService`.
- **Theme & Design Tokens (`lib/core/themes/` & `lib/core/constants/`):**
  - Colors: `AppColors` is the sole application UI palette (`primary`: light `0xFF047857`, dark `0xFF10B981`; `secondary`: light `0xFF0F766E`, dark `0xFF14B8A6`; `tertiary` and semantic status tokens are theme-aware), plus the Material 3 surface hierarchy. Keep feature shortcut identity in `AppFeatureColors` and user/data visualization colors in their owning domain contracts.
  - Typography: `AppTypography` (`badgeText`, `bodyLarge`, `titleMedium`, etc.).
  - Radii & Spacing: `AppRadius.full`, `AppRadius.chip`, `AppRadius.card`, `AppSpacing`.
  - Elevation, Gradients & Motion: `AppElevation`, `AppGradients`, `AppMotion`, `AppThemes`.
  - Breakpoints: `AppBreakpoints` (`mobileSmallMax: 360`, `mobileMax: 600`, `tabletMax: 900`, `desktopMax: 1240`).

## 4. Component Placement & Screen Decomposition Standards
Every widget must be placed strictly according to its responsibility and reuse scope:
1. **Screens (`presentation/screens/`):**
   - Page-level composition ONLY.
   - Responsibilities: Assemble page layout, arrange feature-specific and shared widgets, connect screen to GetxController.
   - **Prohibition:** Screens must NOT contain large custom widget classes, complex list-item cards, reusable form components, or dialog content inline.
2. **Feature-Specific Widgets (`presentation/widgets/`):**
   - Default location for widgets specific to that business feature (e.g., `network_pos_card.dart`, `network_pos_search_filter_header.dart`, `link_pos_bottom_sheet.dart`).
   - Do NOT place feature-specific components in `lib/widgets/`.
3. **Shared Generic Widgets (`lib/widgets/`):**
   - Exclusively for feature-independent, generic UI components (buttons, text fields, generic dialogs, empty states, custom switches). Zero NetSales business domain entities or concepts.
4. **Shared Infrastructure (`lib/core/`):**
   - Core services, utilities, exceptions, themes, and configuration. Never presentation widgets.
5. **Decomposition Balance:**
   - Avoid monolithic screens (> 160 lines with embedded complex widgets).
   - Avoid excessive artificial fragmentation (do not extract trivial 2-line containers).

## 5. UI State Coverage & Cursor Pagination Standards
Every view handling asynchronous data must explicitly implement:
- **Loading State:** Content-matching adaptive skeletons through `CustomStateView.loading` + `CustomStateSkeleton` for initial load.
- **Empty State:** Informative empty illustrations and messages.
- **Error State:** Actionable error display with retry capability.
- **Success State:** Loaded content rendered responsively.
- **Cursor Pagination & Load-More:**
  - For growing lists, domain repositories return `PaginatedList<T>`.
  - In-list load-more uses content-matching skeleton (e.g. `NetworkPosCardSkeleton`) appended at the end of the list without resetting existing items.
  - Server-side search and filtering must be debounced (e.g. 300ms) and reset cursor pagination cleanly upon query or filter changes.
  - Client-side in-memory filtering of server datasets is strictly prohibited.

## 6. Centralized Enum Architecture & Semantic Badge System
- **Typed Wire Parsing:** All backend-provided Enums must have typed client Dart representations under `lib/core/enums/` or feature `domain/entities/` with strict `fromWire(String? raw)`.
  - Wire string casing must match backend specifications exactly (UPPERCASE, lowercase, or snake_case).
  - Never alter casing blindly (e.g. no universal `.toUpperCase()`).
  - Always implement an `unknown` fallback case for forward compatibility.
- **Domain Entity Integration:** Domain entities expose typed enum accessors (e.g., `NetworkStatus get typedStatus => NetworkStatus.fromWire(status);`), preserving serialization contracts while maintaining pure Dart safety.
- **Centralized Presentation Registry:**
  - Status display logic (label, icon, semantic tone) must be retrieved exclusively through `EnumPresentationRegistry` (`lib/core/presentation/enums/enum_presentation_registry.dart`).
  - Server-provided localized labels (`*_label`) have first-class precedence; the registry provides localized fallbacks when server labels are absent.
  - Semantic tones are strictly typed via `SemanticTone` (`success`, `warning`, `danger`, `info`, `neutral`, `primary`).
- **Shared Presentation Components:**
  - Status badges must use `CustomStatusBadge` (`lib/widgets/badges/custom_status_badge.dart`).
  - Interactive or compact status tags must use `CustomChip` (`lib/widgets/badges/custom_chip.dart`).
  - **Prohibition:** Never write ad-hoc `switch` statements or conditional color mappings for statuses directly inside screen or widget files.
