import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:waterrem/pages/Home.dart';
import 'package:waterrem/pages/Login.dart';
import 'firebase_options.dart';
import 'package:waterrem/services/notification.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:waterrem/pages/DarkModeNotifier.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Bildirimlerin kurulumu
  var notifications = Notifications();
  await notifications.kurulum();

  // Zaman dilimlerinin yüklenmesi
  tz.initializeTimeZones();

  runApp(
    ChangeNotifierProvider(
        create: (context) => DarkModeNotifier(), child: const MainApp()),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Water',
      home: AuthChecker(), // Giriş yapmış kullanıcıyı kontrol et
    );
  }
}

class AuthChecker extends StatefulWidget {
  const AuthChecker({Key? key}) : super(key: key);

  @override
  _AuthCheckerState createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  bool isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    checkUserLoggedIn();
  }

  void checkUserLoggedIn() {
    FirebaseAuth auth = FirebaseAuth.instance;
    User? user = auth.currentUser;

    setState(() {
      isLoggedIn = user != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoggedIn) {
      return const Home(); // Giriş yapmışsa Home sayfasını aç
    } else {
      return Login(); // Giriş yapmamışsa SignUp sayfasını aç
    }
  }
}
