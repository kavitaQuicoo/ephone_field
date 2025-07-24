import 'package:quicoo_driver_app/core/api/api_requests.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/core/error/exceptions.dart';
import 'package:quicoo_driver_app/core/logging/custom_logger.dart';
import 'package:quicoo_driver_app/features/auth/data/models/country_list_model.dart';
import 'package:quicoo_driver_app/features/auth/data/models/resend_otp_response.dart';
import 'package:quicoo_driver_app/features/auth/data/models/verify_otp_response.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/send_otp.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/verify_otp.dart';
import 'package:quicoo_driver_app/injection_container.dart';

abstract class QuicooRemoteAuthDataSource {
  Future<CountryListResponse> getCountryList();

  Future<SendOtpResponse> resendOtp(SendOtpParams params);

  Future<SendOtpResponse> sendOtp(SendOtpParams params);

  Future<VerifyOtpResponse> verifyOtp(VerifyOtpParams params);
}

class QuicooRemoteAuthDataSourceImpl implements QuicooRemoteAuthDataSource {
  @override
  Future<CountryListResponse> getCountryList() async {
    try {
      final response = await APIService.instance.request(
        ApiRequest.countriesList,
        DioMethod.get,
      );
      if (response.statusCode == 200) {
        final countryListModel = CountryListResponse.fromJson(response.data);
        return countryListModel;
      } else {
        throw ServerException();
      }
    } catch (e) {
      sl<AppLogger>().logger.e(e);

      throw ServerException();
    }
  }

  @override
  Future<SendOtpResponse> resendOtp(SendOtpParams params) async {
    try {
      final response = await APIService.instance.request(
        ApiRequest.resendOTP,
        DioMethod.post,
        param: {'countryId': params.countryID, 'identifier': params.identifier},
      );
      if (response.statusCode == 201) {
        final resendOtpModel = SendOtpResponse.fromJson(response.data);
        return resendOtpModel;
      } else {
        throw ServerException();
      }
    } catch (e) {
      sl<AppLogger>().logger.e("$e at resend otp in data source");

      throw ServerException();
    }
  }

  @override
  Future<SendOtpResponse> sendOtp(SendOtpParams params) async {
    try {
      final response = await APIService.instance.request(
        ApiRequest.sendOTP,
        DioMethod.post,
        param: {
          'countryId': params.countryID,
          'roleId': params.roleID,
          'identifier': params.identifier,
        },
      );
      if (response.statusCode == 200) {
        final resendOtpModel = SendOtpResponse.fromJson(response.data);
        sl<AppLogger>().logger.i(resendOtpModel.otp);
        return resendOtpModel;
      } else {
        throw ServerException();
      }
    } catch (e) {
      sl<AppLogger>().logger.e("$e at send otp in data source");

      throw ServerException();
    }
  }

  @override
  Future<VerifyOtpResponse> verifyOtp(VerifyOtpParams params) async {
    try {
      final response = await APIService.instance.request(
        ApiRequest.verifyOTP,
        DioMethod.post,
        param: {
          'countryId': params.countryID,
          'roleId': params.roleID,
          'identifier': params.identifier,
          'otp': params.otp,
          'appCode': params.appCode,
        },
      );
      if (response.statusCode == 200) {
        final verifyOtpModel = VerifyOtpResponse.fromJson(response.data);

        return verifyOtpModel;
      } else {
        throw ServerException();
      }
    } catch (e) {
      sl<AppLogger>().logger.e("$e} at verify otp in data source");

      throw ServerException();
    }
  }
}
