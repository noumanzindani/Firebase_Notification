import 'dart:math';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sqllite/details_screen.dart';
import 'package:sqllite/firebase_options.dart';
import 'package:sqllite/home_screen.dart';
import 'package:sqllite/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  NotificationService().initNotifications();

  final NotificationAppLaunchDetails? details =
      await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();

  String? payload;
  if (details?.didNotificationLaunchApp ?? false) {
    payload = details!.notificationResponse?.payload;
  }

  runApp(MyApp(initialPayload: payload));
}

// create notification plugin instance
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  final String? initialPayload;
  const MyApp({super.key, this.initialPayload});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  void _handleNotificationTap(String payload) {
    if (payload == "home") {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else if (payload == "details") {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const DetailsScreen()),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _initNotifications();
    if (widget.initialPayload != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleNotificationTap(widget.initialPayload!);
      });
    }
  }

  Future<void> _initNotifications() async {
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInit = DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          _handleNotificationTap(response.payload!);
        }
      },
    );

    // iOS permission
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // Android 13+
    // await flutterLocalNotificationsPlugin
    //     .resolvePlatformSpecificImplementation<
    //         AndroidFlutterLocalNotificationsPlugin>()
    //     ?.requestPermission();
  }

  Future<void> _showNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'channel_id',
          'channel_name',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          // setAsGroupSummary: true
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );
    final random = Random();

    await flutterLocalNotificationsPlugin.show(
      random.nextInt(1000000), // unique notification ID
      'Mutaal Bhai',
      'Mutaal Bhai kasa ha App',
      platformDetails,
      payload: "home",
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      home: Scaffold(
        appBar: AppBar(title: const Text("Local Notifications Demo")),
        body: Center(
          child: ElevatedButton(
            onPressed: _showNotification,
            child: const Text("Show Notification"),
          ),
        ),
      ),
    );
  }
}
