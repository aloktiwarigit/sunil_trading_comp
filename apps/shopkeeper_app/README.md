# shopkeeper_app

Yugma Dukaan Ops â€” the shopkeeper-facing Flutter app for Aarav Living Furniture.

## Local development

### Code analysis

```sh
# Canonical command (used in CI via melos run analyze):
dart analyze --fatal-warnings
```

`flutter analyze` may exit non-zero on info-level lints (prefer_const, require_trailing_commas, etc.) even when there are no warnings or errors. The CI pipeline uses `dart analyze --fatal-warnings` for consistent, stable results. Use the same command locally to avoid false positives.

### Running tests

```sh
# From repo root:
melos run test

# Cross-tenant integrity test (blocks every PR):
melos run test:cross-tenant
```

### Running the app

```sh
melos run dev:shopkeeper
```

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

