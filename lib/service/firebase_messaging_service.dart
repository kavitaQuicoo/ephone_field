// import 'dart:async';
// import 'dart:ui';

// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:get_it/get_it.dart';
// import 'package:quicoo_driver_app/service/audio_service.dart';

// const _previousPickupRequestMessageIdKey =
//     "FCM_PREVIOUS_PICKUPREQUEST_MESSAGE_ID";

// const _previousCancelledMessageIdKey = "FCM_PREVIOUS_CANCELLED_MESSAGE_ID";

// class FirebaseMessagingService {
//   static final FirebaseMessaging _firebaseMessaging =
//       FirebaseMessaging.instance;

//   static Future<void> init() async {
//     // var audioService = AudioService();
//     // var localStorageHelper = LocalStorageHelper();

//     // await localStorageHelper.init();
//     // await audioService.init();
//     // var notificationService = NotificationService();

//     /// Handles notification when app is in backgroud of terminated state
//     FirebaseMessaging.onBackgroundMessage(_onBackgroundMessageReceived);

//     /// Handle when app is in open state
//     FirebaseMessaging.onMessage.listen((message) async {
//       // if (!message.data.containsKey("type")) return;
//       // var messageType = message.data["type"] as String;

//       // if (messageType == "PickupRequestCancelled") {
//       //   var previousMessageId = localStorageHelper.getString(
//       //     _previousCancelledMessageIdKey,
//       //   );

//       //   if (previousMessageId != null &&
//       //       previousMessageId == message.messageId) {
//       //     return;
//       //   }

//       //   await audioService.stopPickupRequestAudio();
//       //   await localStorageHelper.setString(
//       //     _previousCancelledMessageIdKey,
//       //     message.messageId!,
//       //   );
//       //   return;
//       // }

//       // if (messageType == "DutySessionReceivedPickupRequest" ||
//       //     messageType == "PickupUnitReceivedPickupRequest") {
//       //   var pickupRequestId = message.data["PickupRequestId"] as String;
//       //   var previousMessageId = localStorageHelper.getString(
//       //     _previousPickupRequestMessageIdKey,
//       //   );

//       //   if (previousMessageId != null &&
//       //       previousMessageId == message.messageId) {
//       //     return;
//       //   }
//       //   GetIt.I<EventBus>().trigger(
//       //     DutySessionRequestReceivedEvent(int.parse(pickupRequestId)),
//       //   );
//       //   await audioService.playPickupRequestAudio();

//       //   await localStorageHelper.setString(
//       //     _previousPickupRequestMessageIdKey,
//       //     message.messageId!,
//       //   );
//       // }
//       // if (messageType == "PickupRequestAcceptedByDutySession" ||
//       //     messageType == "PickupRequestAcceptedByPickupUnit") {
//       //   var pickupRequestId = message.data["PickupRequestId"] as String;
//       //   await audioService.stopPickupRequestAudio();
//       //   await notificationService.cancelNotification(
//       //     int.parse(pickupRequestId),
//       //   );
//       // }
//     });
//   }

//   static Future<String?> getFcmToken() async {
//     return await _firebaseMessaging.getToken();
//   }
// }

// /// This will handle messages when the app is in terminated state
// @pragma('vm:entry-point')
// Future<void> _onBackgroundMessageReceived(RemoteMessage message) async {
//   // DartPluginRegistrant.ensureInitialized();
//   // const accessTokenKey = 'accessToken';
//   // var audioService = AudioService();
//   // var localStorageHelper = LocalStorageHelper();
//   // var locationHelper = LocationService();
//   // var apiHelper = ApiHelper();
//   // var notificationService = NotificationService();
//   // await localStorageHelper.init();
//   // await audioService.init();

//   // var accessToken = localStorageHelper.getString(accessTokenKey);
//   // apiHelper.updateAuthorizationHeader(accessToken!);

//   // if (!message.data.containsKey("type")) return;
//   // var messageType = message.data["type"] as String;

//   // if (messageType == "location") {
//   //   var locationModel = await locationHelper.getLocation(backgroundMode: true);
//   //   if (locationModel != null) {
//   //     await LocationApi.sendLocation(
//   //       apiHelper,
//   //       PartnerLastLocationInputModel(
//   //         latitude: locationModel.latitude,
//   //         longitude: locationModel.longitude,
//   //       ),
//   //     );
//   //   }
//   // }

//   // if (messageType == "DutySessionReceivedPickupRequest" ||
//   //     messageType == "PickupUnitReceivedPickupRequest") {
//   //   var pickupRequestId = message.data["PickupRequestId"] as String;
//   //   await notificationService.showPickupRequestNotification(
//   //     int.parse(pickupRequestId),
//   //     true,
//   //   );
//   //   var previousMessageId = localStorageHelper.getString(
//   //     _previousPickupRequestMessageIdKey,
//   //   );
//   //   if (previousMessageId != null && previousMessageId == message.messageId) {
//   //     return;
//   //   }

//   //   await audioService.playPickupRequestAudio();
//   //   await localStorageHelper.setString(
//   //     _previousPickupRequestMessageIdKey,
//   //     message.messageId!,
//   //   );
//   // }

//   // if (messageType == "PickupRequestAcceptedByDutySession" ||
//   //     messageType == "PickupRequestAcceptedByPickupUnit") {
//   //   var pickupRequestId = message.data["PickupRequestId"] as String;
//   //   await audioService.stopPickupRequestAudio();
//   //   await notificationService.cancelNotification(int.parse(pickupRequestId));
//   // }

//   // if (messageType == "PickupRequestCancelled") {
//   //   var previousMessageId = localStorageHelper.getString(
//   //     _previousCancelledMessageIdKey,
//   //   );

//   //   if (previousMessageId != null && previousMessageId == message.messageId) {
//   //     return;
//   //   }

//   //   await audioService.stopPickupRequestAudio();
//   //   await localStorageHelper.setString(
//   //     _previousCancelledMessageIdKey,
//   //     message.messageId!,
//   //   );
//   //   return;
//   // }
// }
