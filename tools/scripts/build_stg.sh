#!/bin/bash
flutter run \
  --flavor staging \
  --dart-define-from-file=apps/main_app/configs/staging.json \
  --dart-define=FLAVOR=staging \
  -t apps/main_app/lib/entries/main_stg.dart
