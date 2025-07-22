import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:quicoo_driver_app/core/usecase/usecase.dart';
import 'package:quicoo_driver_app/features/auth/data/models/country_list_model.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/get_country_list.dart';

part 'get_countries_state.dart';
part 'get_countries_cubit.freezed.dart';

class GetCountriesCubit extends Cubit<GetCountriesState> {
  final GetCountryList getCountryList;

  GetCountriesCubit({required this.getCountryList})
    : super(GetCountriesState.initial());

  void getCountries() async {
    emit(GetCountriesState.loading());
    final result = await getCountryList(NoParams());
    result.fold(
      (l) => emit(GetCountriesState.error()),
      (r) => r.data != null
          ? emit(GetCountriesState.countriesLoaded(countries: r.data!))
          : emit(GetCountriesState.error()),
    );
  }
}
