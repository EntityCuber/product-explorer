# Product Explorer

A Flutter app for browsing products from the [DummyJSON Products API](https://dummyjson.com/docs/products).

## Features

- Search with debounce
- Category filter and sorting
- Grid or list view with image, title, price, category and rating, loaded 20 at a time
- Loading, empty and error states with retry
- Pull to refresh
- Product details with image gallery, pricing, specifications and reviews
- Offline access to previously fetched products and viewed images

## Screenshots

| Product list | Product details |
| --- | --- |
| <img src="screenshots/listing.png" width="280" alt="Product list"> | <img src="screenshots/details.png" width="280" alt="Product details"> |

## Setup

Requirements:

- Flutter 3.50.4 (Dart 3.14.4) or newer
- Android SDK and a device or emulator

```sh
flutter pub get
flutter run
```

No API keys or configuration files are needed.

To build a release APK:

```sh
flutter build apk --release
```

The release build is signed with the debug key, so it is not suitable for store distribution.

## Tests

```sh
flutter test
flutter analyze
```

Tests use a fake Dio adapter and an in-memory cache, so they do not need network access.

## Architecture

```
lib/
  constants/         API endpoints
  data/
    models/          API models and JSON parsing
    services/        Dio API client and Hive cache
    repositories/    network requests with cache fallback
  ui/
    core/            theme, formatters, shared widgets
    products/        listing bloc and cubits, screen and card
    product_details/ gallery cubit, details screen and widgets
  app.dart
  locator.dart       get_it registrations
  router.dart        go_router routes
  main.dart
```

```mermaid
flowchart LR
    UI["Screens and widgets"] -->|events| Bloc["ProductsBloc"]
    Bloc -->|states| UI
    Bloc --> Repo["ProductsRepository"]
    Repo -->|network first| Api["ProductsApi (Dio)"]
    Api --> Server[("DummyJSON")]
    Repo -->|if the request fails| Cache[("Hive cache")]
```

Each successful response is also written to the Hive cache.

- **State management:** `flutter_bloc`. `ProductsBloc` handles loading, search, filtering, paging and refresh, using `bloc_concurrency` to cancel outdated requests and drop duplicate page requests. Cubits hold simple state such as the grid or list choice, and `GalleryCubit` tracks the visible image.
- **Dependencies:** registered with `get_it` in `locator.dart`. Tests register fakes in the same locator.
- **Offline support:** requests go to the network first. Each successful page is saved as JSON in a Hive box and used when a later request fails. A banner shows when saved data is on screen. Images are cached by `cached_network_image`.
- **Details screen:** the list endpoint already returns every product field, so the selected product is passed to the details screen without a second request. This also makes details work offline.
- **Models:** the API models are used directly by the UI. A separate domain layer would only duplicate them at this size.

## Limitations

- Only pages loaded while online are available offline.
- An image is available offline only if it was displayed before.
- Android is the only configured platform.
