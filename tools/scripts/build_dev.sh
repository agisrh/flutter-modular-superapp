#!/bin/bash
flutter run \
  --flavor development \
  --dart-define-from-file=apps/main_app/configs/development.json \
  --dart-define=FLAVOR=development \
  -t apps/main_app/lib/entries/main_dev.dart
