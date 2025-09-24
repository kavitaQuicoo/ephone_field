import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectProfileTypeState {
  final String label;
  const SelectProfileTypeState({this.label = "Personal"});

  SelectProfileTypeState copyWith({String? label}) {
    return SelectProfileTypeState(label: label ?? this.label);
  }
}

class SelectProfileTypeNotifier extends StateNotifier<SelectProfileTypeState> {
  SelectProfileTypeNotifier() : super(const SelectProfileTypeState());

  void setProfileType(String label) {
    state = state.copyWith(label: label);
  }
}

final selectProfileTypeProvider = StateNotifierProvider<SelectProfileTypeNotifier, SelectProfileTypeState>(
  (ref) => SelectProfileTypeNotifier(),
);
