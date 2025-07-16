import 'package:bloc/bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'get_contacts_state.dart';
part 'get_contacts_cubit.freezed.dart';

class GetContactsCubit extends Cubit<GetContactsState> {
  GetContactsCubit() : super(GetContactsState.initial());

  /// Request permission to access the device's contacts, and if granted,
  /// loads the contacts and emits [GetContactsState.contactsLoaded] with
  /// the list of contacts. If permission is not granted, emits
  /// [GetContactsState.error].
  Future<void> getContacts() async {
    emit(GetContactsState.loading());
    final permission = await FlutterContacts.requestPermission();
    if (permission) {
      final contacts = await FlutterContacts.getContacts();
      emit(GetContactsState.contactsLoaded(contacts));
    } else {
      emit(GetContactsState.error());
    }
  }
}
