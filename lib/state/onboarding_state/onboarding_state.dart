// onboarding_state.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

class OnboardingState {
  final bool isLoading;
  final String? imageUrl;
  final String? error;

  OnboardingState({
    this.isLoading = false,
    this.imageUrl,
    this.error,
  });

  OnboardingState copyWith({
    bool? isLoading,
    String? imageUrl,
    String? error,
  }) {
    return OnboardingState(
      isLoading: isLoading ?? this.isLoading,
      imageUrl: imageUrl ?? this.imageUrl,
      error: error ?? this.error,
    );
  }
}
