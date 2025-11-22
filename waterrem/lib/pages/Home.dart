import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:waterrem/pages/atom/bottombar.dart';
import 'package:waterrem/services/notification.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:waterrem/pages/DarkModeNotifier.dart';
import 'package:provider/provider.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  double percent = 0.0;
  double targetWaterIntake = 0.0;
  double intake = 0.0;
  double dailyIntake = 0.0, weeklyIntake = 0.0, monthlyIntake = 0.0;
  String lastUpdatedDay = '';
  bool isDarkMode = false;
  TextEditingController customAmountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadDarkMode();
  }

  void _loadData() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    final userDocData = await userDoc.get();

    setState(() {
      targetWaterIntake =
          (userDocData.data()?['targetWaterIntake'] ?? 0).toDouble();
      intake = (userDocData.data()?['intake'] ?? 0).toDouble();
      dailyIntake = (userDocData.data()?['dailyIntake'] ?? 0).toDouble();
      weeklyIntake = (userDocData.data()?['weeklyIntake'] ?? 0).toDouble();
      monthlyIntake = (userDocData.data()?['monthlyIntake'] ?? 0).toDouble();
      lastUpdatedDay =
          userDocData.data()?['lastUpdatedDay']?.toString() ?? today;

      percent = intake / targetWaterIntake;
    });
  }

  void _updateIntake(double intake) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);

    await userDoc.update({
      'intake': intake,
    });
  }
void saveIntakeToFirestore(double amount, DateTime date) async {
  try {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final dateString = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final timeString = "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}"; // Zamanı HH:mm:ss formatında al
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    final intakeData = {
      'intake': amount, // Sadece o an alınan miktarı kaydet
      'date': date,
      'time': timeString, // Veriye zamanı ekle
    };
    await userDoc.collection('intakeHistory').add(intakeData); // Belirli bir dökümana eklemek yerine koleksiyon içine yeni bir belge ekle
    print('Intake data saved to Firestore.');
  } catch (e) {
    print('Error saving intake data: $e');
  }
}

  void _increasePercent(int amount) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final userId = user.uid;
      final userDoc =
          FirebaseFirestore.instance.collection('users').doc(userId);
      final dailyIntakeDoc = userDoc.collection('dailyIntake').doc(today);

      await dailyIntakeDoc.set({
        'intake': FieldValue.increment(amount),
      }, SetOptions(merge: true));

      await userDoc.update({
        'dailyIntake': dailyIntake + amount,
        'weeklyIntake': weeklyIntake + amount,
        'monthlyIntake': monthlyIntake + amount,
        'lastUpdatedDay': today,
      });
         saveIntakeToFirestore(amount.toDouble(), DateTime.now()); 

      setState(() {
        dailyIntake += amount;
        weeklyIntake += amount;
        monthlyIntake += amount;
        lastUpdatedDay = today;

        intake += amount;
        percent = intake / targetWaterIntake;

        if (percent > 1.0) {
          percent = 0.0;
          intake = 0.0;

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('CONGRATULATIONS!'),
                content: Text('You have successfully completed your goal.'),
                actions: <Widget>[
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text('Thanks'),
                  ),
                ],
              );
            },
          );
        }
      });

      _updateIntake(intake);
      saveIntakeToFirestore(amount.toDouble(), DateTime.now()); // Günlük intake kaydetme fonksiyonunu çağırma
      if (intake >= 1500 && intake - amount < 1500) {
        Notifications().bildirimgoster();
      }
    }
  }

  void _increaseCustomAmount() {
    final amount = int.tryParse(customAmountController.text) ?? 0;
    if (amount > 0) {
      _increasePercent(amount);
      customAmountController.clear();
    }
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
          "Water Reminder",
          style: TextStyle(
              color: darkModeNotifier.isDarkMode
                  ? Color.fromRGBO(145, 145, 145, 0.91)
                  : Color.fromARGB(255, 255, 255, 255),
              fontWeight: FontWeight.bold,
              fontSize: 24),
        ),
        centerTitle: true,
        toolbarHeight: 45,
        leading: Container(),
        actions: [
          IconButton(
            onPressed: () {
              darkModeNotifier.toggleDarkMode(); // Dark mode toggle
            },
            icon: Icon(
              darkModeNotifier.isDarkMode
                  ? Icons.dark_mode
                  : Icons.light_mode, // Dynamic icon change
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
            Positioned(
              bottom: 10,
              child: Text(
                'Target: ${targetWaterIntake.toStringAsFixed(0)} ml',
                style: TextStyle(
                  color: darkModeNotifier.isDarkMode
                      ? Color.fromRGBO(29, 40, 69, 0.91)
                      : Color.fromARGB(255, 255, 255, 255),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Center(
                child: TweenAnimationBuilder(
                  duration: Duration(milliseconds: 300),
                  tween: Tween<double>(begin: 0.0, end: percent),
                  builder: (context, double value, child) {
                    return CircularPercentIndicator(
                      radius: 130,
                      lineWidth: 13.0,
                      percent: percent,
                      progressColor: darkModeNotifier.isDarkMode
                          ? Color.fromRGBO(29, 40, 69, 0.91)
                          : Color.fromARGB(255, 75, 159, 255),
                      backgroundColor: Colors.black12,
                      center: GestureDetector(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "${(intake).toStringAsFixed(0)}ml",
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 131, 131, 131),
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                "${(percent * 100).toStringAsFixed(1)}%",
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 131, 131, 131),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: customAmountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Enter custom amount (ml)',
                        labelStyle: TextStyle(
                          color: darkModeNotifier.isDarkMode
                              ? Color.fromRGBO(145, 145, 145, 0.91)
                              : Color.fromARGB(255, 255, 255, 255),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: darkModeNotifier.isDarkMode
                                ? Color.fromRGBO(145, 145, 145, 0.91)
                                : Color.fromARGB(255, 255, 255, 255),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: darkModeNotifier.isDarkMode
                                ? Color.fromRGBO(145, 145, 145, 0.91)
                                : Color.fromARGB(255, 255, 255, 255),
                          ),
                        ),
                      ),
                      style: TextStyle(
                        color: darkModeNotifier.isDarkMode
                            ? Color.fromRGBO(145, 145, 145, 0.91)
                            : Color.fromARGB(255, 255, 255, 255),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _increaseCustomAmount,
                    child: Text('Add'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkModeNotifier.isDarkMode
                          ? Color.fromRGBO(29, 40, 69, 0.91)
                          :  Color.fromARGB(255, 133, 202, 225),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Expanded(
              child: GridView.count(
                mainAxisSpacing: 0,
                crossAxisCount: 2,
                shrinkWrap: true,
                children: [
                  _waterIntakeButton(100, 'assets/drop.png'),
                  _waterIntakeButton(200, 'assets/cup.png'),
                  _waterIntakeButton(300, 'assets/glassof.png'),
                  _waterIntakeButton(400, 'assets/water.png'),
                ],
              ),
            ),
          ],
        ),
      ),
            bottomNavigationBar: const BottomBar(),
    );
  }
  Widget _waterIntakeButton(int amount, String imagePath) {
    final darkModeNotifier = Provider.of<DarkModeNotifier>(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.0, horizontal: 25.0),
      child: InkWell(
        onTap: () {
          _increasePercent(amount);
        },
        borderRadius: BorderRadius.circular(12.0),
        child: Container(
          width: 50,
          height: 25,
          decoration: BoxDecoration(
            color: darkModeNotifier.isDarkMode
                ? Color.fromRGBO(29, 40, 69, 0.91)
                : Color.fromARGB(255, 255, 255, 255).withOpacity(0.2),
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: [
              BoxShadow(
                color: Color.fromARGB(255, 75, 159, 255).withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                imagePath,
                width: 30,
                height: 40,
              ),
              const SizedBox(width: 15),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$amount ml',
                    style: TextStyle(
                        color: darkModeNotifier.isDarkMode
                            ? Color.fromRGBO(145, 145, 145, 0.91)
                            : Color.fromARGB(255, 255, 255, 255),
                        fontSize: 21,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDarkMode);
  }

  // Karanlık mod durumunu yüklemek için
  void _loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    final darkMode = prefs.getBool('isDarkMode') ?? false;
    setState(() {
      isDarkMode = darkMode;
    });
  }
}
