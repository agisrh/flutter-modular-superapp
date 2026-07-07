import 'package:flutter/material.dart';

/// Data model representing a single onboarding step.
class OnboardingData {
  final String title;
  final String subtitle;
  final Widget illustration;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.illustration,
  });
}
