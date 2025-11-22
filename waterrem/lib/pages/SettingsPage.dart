import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart'; // url_launcher paketini ekleyin
import 'package:waterrem/pages/AccountPage.dart';
import 'package:waterrem/pages/DarkModeNotifier.dart';
import 'package:waterrem/services/notification.dart';
import 'package:waterrem/pages/atom/bottombar.dart';
import 'package:waterrem/pages/Login.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = false;
  late Notifications _notifications;
  int age = 25;
  int height = 170;
  int weight = 70;
  double activityLevel = 1.0;
  int targetWaterIntake = 1900;
  String _selectedGender = 'Male'; 
    User? user;

  Future<void> _checkNotificationStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? false;
    });
  }

  void _selectMale() {
    setState(() {
      _selectedGender = 'Male';
    });
  }

  void _selectFemale() {
    setState(() {
      _selectedGender = 'Female';
    });
  }

  @override
  void initState() {
    _notifications = Notifications();
    _checkNotificationStatus();
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _fetchUserData(user!.uid);
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', value);
    setState(() {
      _notificationsEnabled = value;
      if (_notificationsEnabled) {
        _notifications.enableNotifications();
      } else {
        _notifications.disableNotifications();
      }
    });
  }

  Future<void> _openPrivacyPolicy() async {
    const url = 'https://www.nema-winkelmann.com/index.php?id=9';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      // Eğer URL'ye erişilemiyorsa, kullanıcıya bir hata mesajı gösterin
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Hata'),
          content: Text(
              'The URL cannot be accessed. Please check your internet collection.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Tamam'),
            ),
          ],
        ),
      );
    }
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => Login()),
    );
  }

  Future<void> _fetchUserData(String userId) async {
    DocumentSnapshot userData =
        await FirebaseFirestore.instance.collection('users').doc(userId).get();
    setState(() {
      age = userData.exists ? userData['age'].toInt() : 25;
      height = userData.exists ? userData['height'].toInt() : 170;
      weight = userData.exists ? userData['weight'].toInt() : 70;
      activityLevel = userData.exists ? userData['activityLevel'].toDouble() :  1.0;
      _selectedGender = userData.exists ? userData['gender'] : 'Male';
    });
  }

  int _calculateWaterIntake() {
    // Temel su ihtiyacı
    double basicWaterIntake = weight * 30; // kg başına 30 ml

    // Aktiviteye bağlı ek su ihtiyacı
    double activityWaterIntake =
        weight * 12.5 * activityLevel; // kg başına saat başına 12.5 ml

    // Boya bağlı su ihtiyacı faktörü (örneğin, 170 cm boy için 1.0 katsayısı, her 10 cm artış/azalış için ±0.05)
    double heightFactor = 1.0 + ((height - 170) / 10) * 0.05;

    // Cinsiyete bağlı faktör (erkekler için %10 daha fazla)
    double genderFactor = (_selectedGender == 'Male') ? 1.1 : 1.0;

    // Yaşa bağlı faktör
    double ageFactor = (age < 30)
        ? 1.0
        : (age < 55)
            ? 0.95
            : 0.9;

    // Toplam su ihtiyacı
    double totalWaterIntake = (basicWaterIntake + activityWaterIntake) *
        heightFactor *
        genderFactor *
        ageFactor;

    return totalWaterIntake.toInt();
  }

  @override
  Widget build(BuildContext context) {
    int suggestedWaterIntake = _calculateWaterIntake();
    final darkModeNotifier = Provider.of<DarkModeNotifier>(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: darkModeNotifier.isDarkMode
            ? Color.fromRGBO(35, 62, 72, 0.913)
            : Color.fromARGB(255, 133, 202, 225),
        title: Text(
          'SETTINGS',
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
        child: Column(
          children: [
            ListTile(
              title: Text(
                "Your Account",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              trailing: Icon(Icons.arrow_forward_ios, color: Colors.white),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AccountPage()),
                );
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.notifications, color: Colors.white),
              title: Text(
                "Notifications",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              trailing: Switch(
                value: _notificationsEnabled,
                onChanged: (bool value) {
                  _toggleNotifications(value);
                },
              ),
            ),
            Divider(),
            // Hesaptan çıkış yapma düğmesi
            ListTile(
              leading: Icon(Icons.exit_to_app, color: Colors.white),
              title: Text(
                "Log Out",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              onTap: _logout,
            ),
            Divider(),
            ListTile(
              leading:
                  Icon(Icons.water_drop, color: Colors.blue), // Damla ikonu
              title: Text(
                'Recommended Water Intake: $suggestedWaterIntake ml',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomBar(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openPrivacyPolicy,
        label: Text('Privacy Policy'),
        icon: Icon(Icons.privacy_tip),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
