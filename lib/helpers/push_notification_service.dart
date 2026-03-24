import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:app_badge_plus/app_badge_plus.dart'; // ✅ correct package
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:one_context/one_context.dart';

import '../repository/app_info_repository.dart';
import '../screens/app_navigation.dart';
import '../screens/auth/signin/signin.dart';
import '../screens/my_dashboard_pages/interest/my_interest.dart';
import '../screens/my_dashboard_pages/interest_request/interest_requests.dart';
import '../screens/profile_and_gallery_picture_rqst/gallery_picture_view_rqst.dart';
import 'package:active_matrimonial_flutter_app/screens/profile_and_gallery_picture_rqst/picture_profile_view_rqst.dart';
import '../screens/user_pages/user_public_profile.dart';
import 'navigator_push.dart';
import 'shared_pref.dart';

final FirebaseMessaging _fcm = FirebaseMessaging.instance;

const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  importance: Importance.max,
  showBadge: true,  // ← this enables Number badge on supported launchers
);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

class PushNotificationService {
  Future<void> initNotifications() async {
    await _fcm.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    final fCMToken = await _fcm.getToken();

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    if (fCMToken != null && SharedPref().isLoggedIn) {
      await AppInfoRepository()
          .getDeviceTokenUpdateResponse(deviceToken: fCMToken);
    }

    FirebaseMessaging.onMessage.listen((event) async {
      RemoteNotification? notification = event.notification;
      AndroidNotification? android = event.notification?.android;

      FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

      const initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
      const initializationSettingsDarwin = DarwinInitializationSettings();
      const initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      @pragma('vm:entry-point')
      void onDidReceiveNotificationResponse(
          NotificationResponse notificationResponse) async {
        await _handleMessage(event);
      }

      plugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
        onDidReceiveBackgroundNotificationResponse:
        onDidReceiveNotificationResponse,
      );

      if (notification != null && android != null) {
        plugin.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(channel.id, channel.name),
          ),
        );

        // ✅ Increment launcher badge on foreground notification
        try {
          final supported = await AppBadgePlus.isSupported();
          if (supported) AppBadgePlus.updateBadge(1);
        } catch (_) {}
      }
    });

    // User taps notification from background/terminated state
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      // ✅ Clear launcher badge when user opens notification
      try {
        AppBadgePlus.updateBadge(0);
      } catch (_) {}
      await _handleMessage(message);
    });
  }
}

_handleMessage(RemoteMessage message) {
  if (SharedPref().isLoggedIn == false) {
    OneContext().showDialog(
        builder: (context) => AlertDialog(
          title: const Text("You are not logged in"),
          content: const Text("Please log in"),
          actions: [
            TextButton(
                child: const Text('close'),
                onPressed: () => OneContext().popDialog()),
            TextButton(
                child: const Text('Login'),
                onPressed: () {
                  OneContext().popDialog();
                  OneContext().push(
                      MaterialPageRoute(builder: (_) => Login()));
                }),
          ],
        ));
    return;
  }
  switch (message.data['route']) {
    case 'express_interest':
      NavigatorPush.push(OneContext().context, const InterestRequest());
      break;
    case 'accept_interest':
      NavigatorPush.push(OneContext().context, const MyInterest());
      break;
    case 'profile_picture_view':
      NavigatorPush.push(OneContext().context, PictureProfileViewRqst());
      break;
    case 'gallery_image_view':
      NavigatorPush.push(
          OneContext().context, const GalleryProfileViewRqst());
      break;
    case 'reject_profile_image_view_request':
      NavigatorPush.push(OneContext().context, const AppNavigation());
      break;
    case 'accept_profile_picture_view_request':
    case 'accept_gallery_image_view_request':
    case 'reject_gallery_image_view_request':
      NavigatorPush.push(
          OneContext().context,
          UserPublicProfile(userId: message.data['notify_by']!));
      break;
  }
}