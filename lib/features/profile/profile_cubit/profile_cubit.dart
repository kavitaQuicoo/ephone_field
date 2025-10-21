import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:quicoo_driver_app/features/profile/i_user_profile_api.dart';
import 'package:quicoo_driver_app/features/profile/models/otp_resend_model.dart';
import 'package:quicoo_driver_app/features/profile/models/profile_verify.dart';
import 'package:quicoo_driver_app/features/profile/models/user_modal.dart';
import '../models/update_profile.dart';

part "profile_state.dart";
part 'profile_cubit.freezed.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final IUserProfileApi userProfileApi;

  ProfileCubit(this.userProfileApi) : super(const ProfileState.initial());
  final nameRegExp = RegExp(r'^[a-zA-Z]+$');

  String? validateFirstName(String value) {
    if (!nameRegExp.hasMatch(value)) {
      return 'The first name may only contain alphabetical characters.';
    }
    return null; // Valid
  }

  String? validateLastName(String value) {
    if (!nameRegExp.hasMatch(value)) {
      return 'The last name may only contain alphabetical characters.';
    }
    return null; // Valid
  }

  Future<void> updateUserProfile(ProfileParam param) async {
    emit(ProfileState.loading());
    print("====params. ${jsonEncode(param)}");
    final result = await userProfileApi.updateProfile(param);
    print("====result. ${result.data}");
    if (result.isSuccess) {
      emit(ProfileState.updated(result.data!));
    } else {
      emit(ProfileState.error(result.message ?? ""));
    }
  }
  

  Future<void> verifyUserProfile(ProfileVerificationParams param) async {
    emit(ProfileState.resendOtpLoading());
    final result = await userProfileApi.verifyProfile(param);
    if (result.isSuccess) {
      emit(ProfileState.verified());
    } else {
      emit(ProfileState.error(result.message ?? ""));
    }
  }

  Future<void> resendOtpProfile(String type) async {
    emit(ProfileState.resendOtpLoading());
    final result = await userProfileApi.resendOtpProfile(type);
    print("====>${result.data}");
    if (result.isSuccess) {
      emit(ProfileState.resendOtp(result.data!));
    } else {
      emit(ProfileState.error(result.message ?? ""));
    }
  }
}
