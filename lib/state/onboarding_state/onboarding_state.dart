import 'package:collection/collection.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:quicoo_driver_app/features/auth/i_services_api.dart';
import 'package:quicoo_driver_app/features/auth/models/services_model.dart';
import 'package:quicoo_driver_app/features/auth/models/tern_and_condition_documents.dart';
import 'package:quicoo_driver_app/features/profile/i_user_profile_api.dart';
import 'package:quicoo_driver_app/features/profile/models/update_profile.dart';
import 'package:quicoo_driver_app/state/get_data_event.dart';
import 'package:quicoo_driver_app/state/onboarding_state/models/cities_model.dart';
import 'package:file_picker/file_picker.dart';
import 'package:quicoo_driver_app/state/onboarding_state/models/visa_class_model.dart';

class OnboardingState extends StateContainer {
  final IUserProfileApi userProfileApi;
  final IServicesApi servicesApi;

  OnboardingState(
    this.userProfileApi,
    this.servicesApi,
 
    EventBus eventBus,
  ) : super(eventBus);

  CityModel? _selectedCity;
  CityModel? get selectedCity => _selectedCity;

  void setSelectedcountry(CityModel? city) {
    _selectedCity = city;
    notifyListeners();
  }

  CitiesModel? _citites;
  CitiesModel? get cities => _citites;



  Future<ApiResponse> triggerGetData() async {
    await Future.delayed(Duration(seconds: 1));
    return ApiResponse(responseCode: 200);
    triggerEvent(GetDataEvent());
  }

  Future<ApiResponse> updateProfile(
    String userGuid, [
    String? countryCode,
  ]) async {
    var result = await userProfileApi.updateProfile(
      ProfileParam(
        userGuid: userGuid,
        countryCode: countryCode,
        serviceGuids: _selectedServices.map((s) => s.serviceGuid).toList(),
        pricingModel: _selectedPricingOption,
        cityGuid: _selectedCity?.cityGuid,
        cityName: _selectedCity?.cityName,
      ),
    );
    return result;
  }

  Future<ApiResponse<String?>> uploadProfilePicture() async {
    try {
      XFile? pickedFile = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
      );

      if (pickedFile != null) {
        final formData = FormData.fromMap({
          'mediaSection': 'PictureDriver',
          'picture': await MultipartFile.fromFile(
            pickedFile.path,
            filename: pickedFile.name,
          ),
        });

        var result = await userProfileApi.uploadProfilePicture(formData);
        return result;
      }
      return ApiResponse.success(null);
    } catch (e) {
      return ApiResponse.failure();
    }
  }

  ServicesModel? _serives;
  ServicesModel? get serives => _serives;

  Future<ApiResponse<void>> getServices() async {
    var result = await servicesApi.fetchServices();
    if (result.isSuccess) {
      _serives = result.data!;
      notifyListeners();
    }
    return result;
  }

  final List<ServiceModel> _selectedServices = [];
  List<ServiceModel> get selectedServices => _selectedServices;
  void addOrRemoveServives(ServiceModel service) {
    var s = _selectedServices.firstWhereOrNull(
      (e) => e.serviceGuid == service.serviceGuid,
    );
    if (s == null) {
      _selectedServices.add(service);
    } else {
      _selectedServices.removeWhere((e) => e.serviceGuid == s.serviceGuid);
    }
    notifyListeners();
  }

  // Predefined list of documents
  final List<DriverDocument> driverDocuments = [
    DriverDocument(id: 1, name: 'Driver Agreement'),
    DriverDocument(id: 2, name: 'Driver Software Licence Agreement'),
    DriverDocument(id: 3, name: 'Anti Fraud Policy'),
    DriverDocument(id: 4, name: 'Complaint Handling Policy'),
    DriverDocument(id: 5, name: 'Driver Fatigue Management Policy'),
    DriverDocument(id: 6, name: 'General Terms for Driver Offers'),
    DriverDocument(id: 7, name: 'Standard Terms for Delivery Services'),
    DriverDocument(id: 8, name: 'Driver Facial Verification Notice'),
    DriverDocument(id: 9, name: 'Privacy Policy'),
  ];



  Future<ApiResponse<void>> updateDocumentAcceptance(
    String userGuid,
    DriverDocument dc,
  ) async {
    var result = await userProfileApi.updateProfile(
      ProfileParam(userGuid: userGuid, policyGuid: dc.name),
    );

    if (result.isSuccess) {
      final doc = driverDocuments.firstWhere(
        (d) => d.id == dc.id,
        orElse: () => throw Exception('Document with id  not found'),
      );
      doc.updateDocumentAcceptance(true);
    }
    notifyListeners();
    return result;
  }

  String? _selectedPricingOption;
  String? get selectedPricingOption => _selectedPricingOption;

  void setPricingOption(String pricingOptions) {
    _selectedPricingOption = pricingOptions;
    notifyListeners();
  }
}
