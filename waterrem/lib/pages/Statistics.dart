import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:waterrem/pages/atom/bottombar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:waterrem/pages/DarkModeNotifier.dart';
import 'package:provider/provider.dart';
import 'dart:math';

class DayData {
  final String day;
  final int intake;

  DayData(this.day, this.intake);
}

class WeekData {
  final String week;
  final double intake;

  WeekData(this.week, this.intake);
}

class MonthData {
  final String month;
  final double intake;

  MonthData(this.month, this.intake);
}

class Statistics extends StatefulWidget {
  const Statistics({Key? key}) : super(key: key);

  @override
  _StatisticsState createState() => _StatisticsState();
}

class _StatisticsState extends State<Statistics> {
  String selectedInterval = 'DAILY';
  double dailyIntake = 0.0, weeklyIntake = 0.0, monthlyIntake = 0.0;
  List<DayData> _dailyData = [];
  List<WeekData> _weeklyData = [];
  List<MonthData> _monthlyData = [];
  List<Map<String, dynamic>> _waterIntakeLogs = [];
  late PageController _pageController;
  int _currentPageIndex = 0;
  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadData();
    _loadDailyData();
    _loadWeeklyData();
    _loadMonthlyData();
    _loadIntakeLogs();
  }

  void _loadIntakeLogs() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    final intakeHistoryCollection = userDoc.collection('intakeHistory');

    try {
      final logs = await intakeHistoryCollection.get();
      setState(() {
        _waterIntakeLogs = logs.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id; // Belge kimliğini veriye ekleyin
          return data;
        }).toList();
      });
    } catch (e) {
      print('Error fetching intake logs: $e');
    }
  }

  void _deleteIntakeLog(int index) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    final intakeHistoryCollection = userDoc.collection('intakeHistory');

    try {
      final docId = _waterIntakeLogs[index]['id'];
      await intakeHistoryCollection.doc(docId).delete();
      setState(() {
        _waterIntakeLogs.removeAt(index);
      });
      print('Intake log deleted successfully.');
    } catch (e) {
      print('Error deleting intake log: $e');
    }
    // Su alım verilerini yeniden yükle
    _loadData();
    _loadDailyData();
    _loadWeeklyData();
    _loadMonthlyData();
  }

  void saveIntakeToFirestore(double amount, DateTime date) async {
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final dateString =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final timeString =
          "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}"; // Zamanı HH:mm:ss formatında al
      final userDoc =
          FirebaseFirestore.instance.collection('users').doc(userId);
      final intakeData = {
        'intake': amount, // Sadece o an alınan miktarı kaydet
        'date': date,
        'time': timeString, // Veriye zamanı ekle
      };
      await userDoc.collection('intakeHistory').add(
          intakeData); // Belirli bir dökümana eklemek yerine koleksiyon içine yeni bir belge ekle
      print('Intake data saved to Firestore.');
    } catch (e) {
      print('Error saving intake data: $e');
    }
  }

  Future<void> _loadData() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    final userDocData = await userDoc.get();

    setState(() {
      dailyIntake = (userDocData.data()?['dailyIntake'] ?? 0).toDouble();
      weeklyIntake = (userDocData.data()?['weeklyIntake'] ?? 0).toDouble();
      monthlyIntake = (userDocData.data()?['monthlyIntake'] ?? 0).toDouble();
    });
  }

  void _loadDailyData() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    final dailyIntakeCollection = userDoc.collection('dailyIntake');

    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(Duration(days: 6));

    List<DayData> dailyData = [];

    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final dateStr =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final dayName =
          ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"][date.weekday - 1];

      try {
        final dailyDoc = await dailyIntakeCollection.doc(dateStr).get();
        final intake = dailyDoc.exists
            ? (dailyDoc.data()?['intake'] ?? 0).toDouble()
            : 0.0;

        dailyData.add(DayData(dayName, intake.toInt()));
      } catch (e) {
        print('Error fetching data for $dateStr: $e');
      }
    }

    setState(() {
      _dailyData = dailyData;
    });
  }

  void _loadWeeklyData() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    final dailyIntakeCollection = userDoc.collection('dailyIntake');

    final now = DateTime.now();
    final weeks = List.generate(4, (index) {
      final startOfWeek =
          now.subtract(Duration(days: now.weekday - 1 + (7 * index)));
      final endOfWeek = startOfWeek.add(Duration(days: 6));
      return {'start': startOfWeek, 'end': endOfWeek};
    });

    List<WeekData> weeklyData = [];

    for (int i = 0; i < weeks.length; i++) {
      final week = weeks[i];
      final startOfWeek = week['start']!;
      final endOfWeek = week['end']!;
      double weeklyIntake = 0.0;

      for (int j = 0; j < 7; j++) {
        final date = startOfWeek.add(Duration(days: j));
        final dateStr =
            "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

        try {
          final dailyDoc = await dailyIntakeCollection.doc(dateStr).get();
          final intake = dailyDoc.exists
              ? (dailyDoc.data()?['intake'] ?? 0).toDouble()
              : 0.0;
          weeklyIntake += intake;
        } catch (e) {
          print('Error fetching data for $dateStr: $e');
        }
      }

      weeklyData.add(WeekData('Week ${i + 1}', weeklyIntake));
    }

    setState(() {
      _weeklyData = weeklyData;
    });
  }

  void _loadMonthlyData() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    final dailyIntakeCollection = userDoc.collection('dailyIntake');

    final now = DateTime.now();
    final months = List.generate(12, (index) {
      final startOfMonth = DateTime(now.year, index + 1, 1);
      final endOfMonth =
          DateTime(now.year, index + 1, DateTime(now.year, index + 2, 0).day);
      return {'start': startOfMonth, 'end': endOfMonth};
    });

    List<MonthData> monthlyData = [];

    await Future.forEach(months, (month) async {
      final startOfMonth = month['start']!;
      final endOfMonth = month['end']!;
      double monthlyIntake = 0.0;

      for (int j = 0; j < endOfMonth.day; j++) {
        final date = startOfMonth.add(Duration(days: j));
        final dateStr =
            "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

        try {
          final dailyDoc = await dailyIntakeCollection.doc(dateStr).get();
          final intake = dailyDoc.exists
              ? (dailyDoc.data()?['intake'] ?? 0).toDouble()
              : 0.0;
          monthlyIntake += intake;
        } catch (e) {
          print('Error fetching data for $dateStr: $e');
        }
      }

      monthlyData.add(
          MonthData(DateFormat.MMMM().format(startOfMonth), monthlyIntake));
    });

    setState(() {
      _monthlyData = monthlyData;
    });
  }

  Widget _buildWaterIntakeLogs(List<Map<String, dynamic>> waterIntakeLogs) {
    final darkModeNotifier = Provider.of<DarkModeNotifier>(context);
    return Expanded(
      child: ListView.builder(
        itemCount: waterIntakeLogs.length,
        itemBuilder: (context, index) {
          final log = waterIntakeLogs[index];
          final Timestamp timestamp = log['date'];
          final DateTime date = timestamp.toDate();
          final intake = log['intake'];
          final time = DateFormat('HH:mm:ss').format(date);

          return ListTile(
            title: Text(' ${DateFormat('yyyy-MM-dd').format(date)}'),
            subtitle: Text('Amount: $intake, Time: $time ',
                style: TextStyle(
                    color: darkModeNotifier.isDarkMode
                        ? Color.fromRGBO(7, 7, 7, 0.91)
                        : Color.fromRGBO(145, 145, 145, 0.91),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Roboto')),
            trailing: IconButton(
              icon: Icon(Icons.delete , color:darkModeNotifier.isDarkMode
                        ? Color.fromRGBO(7, 7, 7, 0.91)
                        : Color.fromRGBO(145, 145, 145, 0.91), ),
              onPressed: () {
                _deleteIntakeLog(index);
              },
            ),
          );
        },
      ),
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
          'STATISTICS',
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedInterval = 'DAILY';
                      _loadDailyData();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkModeNotifier.isDarkMode
                        ? Colors.grey[800]
                        : Colors.blue,
                  ),
                  child: Text(
                    'DAILY',
                    style: TextStyle(
                      color: darkModeNotifier.isDarkMode
                          ? Color.fromRGBO(145, 145, 145, 0.91)
                          : Color.fromARGB(255, 255, 255, 255),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedInterval = 'WEEKLY';
                      _loadWeeklyData();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkModeNotifier.isDarkMode
                        ? Colors.grey[800]
                        : Colors.blue,
                  ),
                  child: Text(
                    'WEEKLY',
                    style: TextStyle(
                      color: darkModeNotifier.isDarkMode
                          ? Color.fromRGBO(145, 145, 145, 0.91)
                          : Color.fromARGB(255, 255, 255, 255),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedInterval = 'MONTHLY';
                      _loadMonthlyData();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkModeNotifier.isDarkMode
                        ? Colors.grey[800]
                        : Colors.blue,
                  ),
                  child: Text(
                    'MONTHLY',
                    style: TextStyle(
                      color: darkModeNotifier.isDarkMode
                          ? Color.fromRGBO(145, 145, 145, 0.91)
                          : Color.fromARGB(255, 255, 255, 255),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Text('$selectedInterval',
                style: TextStyle(
                    color: darkModeNotifier.isDarkMode
                        ? Color.fromRGBO(145, 145, 145, 0.91)
                        : Color.fromARGB(255, 31, 0, 110),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Roboto')),
            SizedBox(height: 50),
            selectedInterval == 'DAILY'
                ? _buildDailyChart(darkModeNotifier.isDarkMode)
                : selectedInterval == 'WEEKLY'
                    ? _buildWeeklyChart(darkModeNotifier.isDarkMode)
                    : _buildMonthlyChart(darkModeNotifier.isDarkMode),
            SizedBox(height: 20),
            Text('Water Intake Logs',
                style: TextStyle(
                    color: darkModeNotifier.isDarkMode
                        ? Color.fromRGBO(145, 145, 145, 0.91)
                        : Color.fromARGB(255, 31, 0, 110),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Roboto')),
            _buildWaterIntakeLogs(_waterIntakeLogs),
          ],
        ),
      ),
      bottomNavigationBar: const BottomBar(),
    );
  }

  Widget _buildDailyChart(bool darkMode) {
    return SfCartesianChart(
      primaryXAxis: CategoryAxis(
        labelStyle: TextStyle(
          color: darkMode ? Colors.white : Colors.black,
        ),
      ),
      series: <ChartSeries>[
        ColumnSeries<DayData, String>(
          dataSource: _dailyData,
          xValueMapper: (DayData data, _) => data.day,
          yValueMapper: (DayData data, _) => data.intake,
          dataLabelSettings: DataLabelSettings(
              isVisible: true,
              textStyle: TextStyle(
                color: darkMode ? Colors.white : Colors.black,
              )),
          color: darkMode ? Colors.blue[300] : Colors.blue,
        )
      ],
    );
  }

  Widget _buildWeeklyChart(bool darkMode) {
    return SfCartesianChart(
      primaryXAxis: CategoryAxis(
        labelStyle: TextStyle(
          color: darkMode ? Colors.white : Colors.black,
        ),
      ),
      series: <ChartSeries>[
        ColumnSeries<WeekData, String>(
          dataSource: _weeklyData,
          xValueMapper: (WeekData data, _) => data.week,
          yValueMapper: (WeekData data, _) => data.intake,
          dataLabelSettings: DataLabelSettings(
              isVisible: true,
              textStyle: TextStyle(
                color: darkMode ? Colors.white : Colors.black,
              )),
          color: darkMode ? Colors.blue[300] : Colors.blue,
        )
      ],
    );
  }

  Widget _buildMonthlyChart(bool darkMode) {
    return SizedBox(
      height: 300, // Grafik yüksekliği
      child: PageView.builder(
        controller: _pageController,
        onPageChanged: (int index) {
          setState(() {
            _currentPageIndex = index;
          });
        },
        itemCount: (_monthlyData.length / 3).ceil(),
        itemBuilder: (BuildContext context, int pageIndex) {
          final startIndex = pageIndex * 3;
          final endIndex = min(
              startIndex + 3,
              _monthlyData
                  .length); // Hatayı düzeltmek için min fonksiyonunu kullan

          final List<MonthData> visibleData =
              _monthlyData.sublist(startIndex, endIndex);

          return SizedBox(
            width: MediaQuery.of(context).size.width,
            child: SfCartesianChart(
              primaryXAxis: CategoryAxis(
                labelStyle: TextStyle(
                  color: darkMode ? Colors.white : Colors.black,
                ),
              ),
              series: <ChartSeries>[
                ColumnSeries<MonthData, String>(
                  dataSource: visibleData,
                  xValueMapper: (MonthData data, _) => data.month,
                  yValueMapper: (MonthData data, _) => data.intake,
                  dataLabelSettings: DataLabelSettings(
                    isVisible: true,
                    textStyle: TextStyle(
                      color: darkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  color: darkMode ? Colors.blue[300] : Colors.blue,
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
