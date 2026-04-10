#!/bin/bash
flutter run \
  --flavor production \
  --dart-define-from-file=apps/main_app/configs/production.json \
  --dart-define=FLAVOR=production \
  -t apps/main_app/lib/entries/main_prd.dart
