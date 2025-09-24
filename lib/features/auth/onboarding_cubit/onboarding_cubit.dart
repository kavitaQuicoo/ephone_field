// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:freezed_annotation/freezed_annotation.dart';
// import 'package:quicoo_driver_app/features/profile/i_user_profile_api.dart';
// import 'package:quicoo_driver_app/features/profile/models/update_profile.dart';
// import 'package:quicoo_driver_app/state/get_country/models/country_data_model.dart';

// part 'onboarding_state.dart';
// part 'onboarding_cubit.freezed.dart';

// class OnboardingCubit extends Cubit<OnboardingState> {
//   final IUserProfileApi userProfileApi;
//   OnboardingCubit(this.userProfileApi) : super(OnboardingState.loading());

//   CountryModel? get selectedCountry =>
//       state is CountrySelected ? (state as CountrySelected).country : null;

//   void setSelectedCountry(CountryModel? country) {
//     emit(OnboardingState.countrySelected(country));
//   }

//   Future<void> updateCountry(String userGuid) async {
//     emit(OnboardingState.loading());

//     final result = await userProfileApi.updateProfile(
//       ProfileParam(
//         userGuid: userGuid,
//         countryCode: selectedCountry?.countryCode,
//       ),
//     );

//     if (result.isSuccess) {
//       emit(OnboardingState.success());
//     } else {
//       emit(OnboardingState.initial());
//     }
//   }
// }
