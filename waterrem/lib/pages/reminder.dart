import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:waterrem/pages/atom/bottombar.dart';
import 'package:provider/provider.dart';
import 'DarkModeNotifier.dart';

class ReminderSettings extends StatefulWidget {
  @override
  _ReminderSettingsState createState() => _ReminderSettingsState();
}

class _ReminderSettingsState extends State<ReminderSettings> {
  late TimeOfDay _selectedTime = TimeOfDay(hour: 9, minute: 0);
  List<TimeOfDay> _reminders = [];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final remindersJson = prefs.getStringList('reminders');
    if (remindersJson != null) {
      setState(() {
        _reminders = remindersJson
            .map((reminder) => TimeOfDay(
                  hour: int.parse(reminder.split(':')[0]),
                  minute: int.parse(reminder.split(':')[1]),
                ))
            .toList();
      });
    }
  }

  void _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final remindersJson = _reminders
        .map((reminder) => '${reminder.hour}:${reminder.minute}')
        .toList();
    await prefs.setStringList('reminders', remindersJson);
  }

  Future<void> _showTimePicker() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );

    if (pickedTime != null) {
      setState(() {
        _selectedTime = pickedTime;
        _reminders.add(pickedTime);
      });
      _saveSettings();
    }
  }

  void _removeReminder(int index) {
    setState(() {
      _reminders.removeAt(index);
    });
    _saveSettings();
  }

  Future<void> _scheduleNotification(TimeOfDay time) async {
    final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    const androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'reminder_channel_id',
      'Reminder Channel',
      channelDescription: 'Channel for reminder notifications',
      importance: Importance.high,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('notification'),
    );

    const platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    tz.initializeTimeZones();
    final location = tz.getLocation('Europe/Istanbul');
    var scheduledDate = tz.TZDateTime(
      location,
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      time.hour,
      time.minute,
    );
    final now = tz.TZDateTime.now(location);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'Su İçme Zamanı!',
      'Su içmeyi unutmayın.',
      scheduledDate,
      platformChannelSpecifics,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Widget build(BuildContext context) {
    final darkModeNotifier = Provider.of<DarkModeNotifier>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: darkModeNotifier.isDarkMode
            ? Color.fromRGBO(35, 62, 72, 0.913)
            : Color.fromARGB(255, 133, 202, 225),
        title: Text(
          'REMINDER',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: darkModeNotifier.isDarkMode
                ? Color.fromRGBO(29, 40, 69, 0.91)
                : Color.fromARGB(255, 255, 255, 255),
          ),
        ),
        toolbarHeight: 45,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            onPressed: () {
              darkModeNotifier.toggleDarkMode();
            },
            icon: Icon(
              darkModeNotifier.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          color: darkModeNotifier.isDarkMode
              ? Color.fromRGBO(35, 62, 72, 0.913)
              : Color.fromARGB(255, 133, 202, 225),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: GestureDetector(
                onTap: _showTimePicker,
                child:Container(
                      height: MediaQuery.of(context).size.height * 0.35,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/alarm.png'),
                          fit: BoxFit.fitHeight,
                          colorFilter: darkModeNotifier.isDarkMode
                            ? ColorFilter.mode(
                                Color.fromRGBO(35, 62, 72, 0.913), // Açık tonlu renk
                                BlendMode.darken,
                              )
                            : null,
                        ),
                      ),
                    ),

              ),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.35 + 20,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Reminder Hours',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: darkModeNotifier.isDarkMode
                        ? Color.fromRGBO(29, 40, 69, 0.91)
                        : Color.fromARGB(255, 255, 255, 255),
                  ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.35 + 50,
              left: 0,
              right: 0,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: _reminders
                        .map(
                          (reminder) => Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                reminder.format(context),
                                style: TextStyle(
                                  fontSize: 18,
                                  color: darkModeNotifier.isDarkMode
                                      ? Color.fromRGBO(29, 40, 69, 0.91)
                                      : Color.fromARGB(255, 255, 255, 255),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete,
                                  color: darkModeNotifier.isDarkMode
                                      ? Color.fromRGBO(29, 40, 69, 0.91)
                                      : Color.fromARGB(255, 255, 255, 255),
                                ),
                                onPressed: () => _removeReminder(
                                    _reminders.indexOf(reminder)),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomBar(),
    );
  }
}
