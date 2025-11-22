
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
class Notifications {
  
  var flp = FlutterLocalNotificationsPlugin();

  Future<void> kurulum() async {
    var androidayari =
        const AndroidInitializationSettings("@mipmap/ic_launcher");
    var iosayar = const DarwinInitializationSettings();
    var kurulumayari =
        InitializationSettings(android: androidayari, iOS: iosayar);
    await flp.initialize(kurulumayari,
        onDidReceiveNotificationResponse: bildirimsecilme);
  }
  
  
    Future<void> enableNotifications() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', true);
  }

  Future<void> disableNotifications() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', false);
  }

  Future<void> bildirimsecilme(
      NotificationResponse notificationResponse) async {
    var payload = notificationResponse.payload;
    if (payload != null) {
      print("bildirim seçildi: $payload");
    }
  }

Future<void> bildirimgoster() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final notificationsEnabled = prefs.getBool('notificationsEnabled') ?? false;

  if (notificationsEnabled) {
    var androidNotificationDetails = const AndroidNotificationDetails(
      "channelId", "channelName",
      channelDescription: "channel açıklama",
      priority: Priority.high,
      importance: Importance.max
    );
    var notificationDetails = NotificationDetails(android: androidNotificationDetails, );

    await flp.show(
      125, 
      "VERY GOOD! ", 
      "You're getting closer to your goal!", 
      notificationDetails,
      payload: "payload içerik"
      
    );
  }
}
  Future<void> bildirimgecikmeligoster() async {
    var androidbildirimdetay = const AndroidNotificationDetails(
        "channelId", "channelName",
        channelDescription: "channel açıklama",
        priority: Priority.high,
        importance: Importance.max);
    var iosbildirimdetay = const DarwinNotificationDetails();
    var bildirimdetay = NotificationDetails(
        android: androidbildirimdetay, iOS: iosbildirimdetay);

    tz.initializeTimeZones();
    var gecikme = tz.TZDateTime.now(tz.local).add(const Duration(seconds:2));
    await flp.zonedSchedule(
        0, "delayed notif title", "delayed notif desc", gecikme, bildirimdetay,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidAllowWhileIdle: true);
  }
  
  
}