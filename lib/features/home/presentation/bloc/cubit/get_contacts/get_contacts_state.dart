part of 'get_contacts_cubit.dart';

@freezed
class GetContactsState with _$GetContactsState {
  const factory GetContactsState.initial() = _Initial;
  const factory GetContactsState.loading() = _Loading;
  const factory GetContactsState.contactsLoaded(List<Contact> contacts) =
      _ContactsLoaded;
  const factory GetContactsState.error() = _Error;
}
