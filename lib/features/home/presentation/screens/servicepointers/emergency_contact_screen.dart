import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/contact.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:quicoo_driver_app/features/home/presentation/bloc/cubit/get_contacts/get_contacts_cubit.dart';
import 'package:sizer/sizer.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class EmergencyContactScreen extends StatelessWidget {
  const EmergencyContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    ValueNotifier<List<Contact>> contactValueNotifier =
        ValueNotifier<List<Contact>>([]);
    final GetContactsCubit getContactsCubit = GetContactsCubit()..getContacts();
    return Container(
      height: 28.h,
      color: AppColors.white,
      child: Column(
        children: [
          SizedBox(height: 2.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.0.w),
            child: Text(
              "Trusted Contacts",
              style: TextStyle(
                color: AppColors.black,
                fontSize: 20.px,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Divider(color: AppColors.grey_50, thickness: 1),
          SizedBox(height: 2.h),
          BlocBuilder<GetContactsCubit, GetContactsState>(
            bloc: getContactsCubit,
            builder: (context, state) {
              return state.when(
                initial: () => Center(
                  child: CircularProgressIndicator(color: AppColors.green_500),
                ),
                loading: () => Center(
                  child: CircularProgressIndicator(color: AppColors.green_500),
                ),
                contactsLoaded: (contacts) => ValueListenableBuilder(
                  valueListenable: contactValueNotifier,
                  builder: (context, value, child) {
                    return SizedBox(
                      width: 100.w,
                      height: 10.h,
                      child: ListView.separated(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 5.w),
                        itemBuilder: (context, index) => index == 5
                            ? Column(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(1.w),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.black,
                                    ),
                                    child: Icon(
                                      CupertinoIcons.add,
                                      color: AppColors.green_500,
                                      size: 32.px,
                                    ),
                                  ),
                                  SizedBox(height: 1.h),
                                  Text(
                                    "Add",
                                    style: TextStyle(
                                      color: AppColors.grey_500,
                                      fontSize: 13.px,
                                    ),
                                  ),
                                ],
                              )
                            : InkWell(
                                onTap: () {
                                  List<Contact> newContact = List.from(value);
                                  if (newContact.any(
                                    (element) =>
                                        element.id == contacts[index].id,
                                  )) {
                                    newContact.remove(contacts[index]);
                                  } else {
                                    newContact.add(contacts[index]);
                                  }
                                  contactValueNotifier.value = newContact;
                                },
                                child: Column(
                                  children: [
                                    Badge(
                                      backgroundColor: AppColors.black,
                                      isLabelVisible: (value.any(
                                        (element) =>
                                            element.id == contacts[index].id,
                                      )),
                                      label: Icon(
                                        Icons.check,
                                        color: AppColors.green_500,
                                        size: 16.px,
                                      ),

                                      child: Container(
                                        padding: EdgeInsets.all(1.w),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.grey_50,
                                        ),
                                        child: Icon(
                                          Icons.person,
                                          color: AppColors.grey_200,
                                          size: 32.px,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 1.h),

                                    Text(
                                      contacts[index].displayName.split(" ")[0],
                                      style: TextStyle(
                                        color: AppColors.grey_500,
                                        fontSize: 13.px,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                        separatorBuilder: (context, index) =>
                            SizedBox(width: 7.w),
                        itemCount: 6,
                      ),
                    );
                  },
                ),
                error: () => Center(child: Text("Error")),
              );
            },
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.0.w),
            child: ValueListenableBuilder(
              valueListenable: contactValueNotifier,
              builder: (context, value, child) {
                return CustomButton(
                  title: "Continue",
                  enabled: value.isNotEmpty,
                  onTap: () {
                    Navigator.pop(context);
                    showTopSnackBar(
                      Overlay.of(context),
                      Material(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 3.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(color: AppColors.grey_50),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(1.w),
                                decoration: BoxDecoration(
                                  color: AppColors.black,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check,
                                  color: AppColors.green_500,
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                "Trip status shared to Trusted Contacts",
                                style: TextStyle(
                                  color: AppColors.black,
                                  fontSize: 16.px,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      displayDuration: Duration(seconds: 1),
                      padding: EdgeInsets.zero,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
