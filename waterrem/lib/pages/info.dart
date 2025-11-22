import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:waterrem/pages/Home.dart';

class Info extends StatefulWidget {
  const Info({Key? key}) : super(key: key);

  @override
  _InfoState createState() => _InfoState();
}

class _InfoState extends State<Info> with SingleTickerProviderStateMixin {
  int age = 25;
  int height = 170;
  int weight = 70;
  double activityLevel = 1.0;
  int targetWaterIntake = 1900;
  String _selectedGender = 'Male'; // Default gender

  String currentSelection = "Yaş";
  int sliderMin = 20;
  int sliderMax = 75;
  int sliderValue = 25;

  User? user;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _fetchUserData(user!.uid);
    }
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<void> _fetchUserData(String userId) async {
    DocumentSnapshot userData =
        await FirebaseFirestore.instance.collection('users').doc(userId).get();
    setState(() {
      age = userData.exists ? userData['age'] : 25;
      height = userData.exists ? userData['height'] : 170;
      weight = userData.exists ? userData['weight'] : 70;
      activityLevel = userData.exists ? userData['activityLevel'] : 1.0;
      targetWaterIntake =
          userData.exists ? userData['targetWaterIntake'] : 1900;
      _selectedGender = userData.exists ? userData['gender'] : 'Male';
    });
  }

  Future<void> _updateUserData() async {
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .set({
          'age': age,
          'height': height,
          'weight': weight,
          'activityLevel': activityLevel,
          'targetWaterIntake': targetWaterIntake,
          'gender': _selectedGender,
        });
        print('User data updated successfully.');
      } else {
        print('Current user is null.');
      }
    } catch (e) {
      print('Error updating user data: $e');
    }
  }

  void _onIconTap(String label) {
    setState(() {
      currentSelection = label;
      if (label == "Age") {
        sliderMin = 15;
        sliderMax = 75;
        sliderValue = age;
      } else if (label == "Height") {
        sliderMin = 150;
        sliderMax = 200;
        sliderValue = height;
      } else if (label == "") {
        sliderMin = 40;
        sliderMax = 150;
        sliderValue = weight;
      } else if (label == "Activity") {
        sliderMin = 1;
        sliderMax = 3;
        sliderValue = activityLevel.toInt();
      }
    });
  }

  void _onSliderChanged(double value) {
    setState(() {
      sliderValue = value.toInt();
      if (currentSelection == "Age") {
        age = sliderValue;
      } else if (currentSelection == "Height") {
        height = sliderValue;
      } else if (currentSelection == "Weight") {
        weight = sliderValue;
      } else if (currentSelection == "Activity") {
        activityLevel = sliderValue.toDouble();
      }
    });
    _updateUserData();
  }

  void _onWaterSliderChanged(double value) {
    setState(() {
      targetWaterIntake = value.toInt();
    });
    _updateUserData();
  }

  void _onSaveButtonPressed() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Home()),
    );
  }

  void _incrementSlider() {
    setState(() {
      if (sliderValue < sliderMax) {
        sliderValue++;
        _onSliderChanged(sliderValue.toDouble());
      }
    });
  }

  void _decrementSlider() {
    setState(() {
      if (sliderValue > sliderMin) {
        sliderValue--;
        _onSliderChanged(sliderValue.toDouble());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 133, 202, 225),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicatorColor: Colors.black,
            indicatorWeight: 3.0,
            tabs: [
              Tab(icon: Icon(Icons.info)),
              Tab(icon: Icon(Icons.water_drop)),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildInfoPage(),
                _buildWaterIntakePage(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoPage() {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 133, 202, 225),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'Tell us a little bit about yourself so we can make a water drinking plan for you',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 230, 230, 225)),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    currentSelection == "Age"
                        ? "Your age $age "
                        : currentSelection == "Height"
                            ? "Your height $height cm"
                            : currentSelection == "Weight"
                                ? "Your weight $weight kg"
                                : "Your activity level  $activityLevel",
                    selectionColor: Color.fromARGB(255, 255, 255, 255),
                    style: const TextStyle(fontSize: 32),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(Icons.remove),
                        onPressed: _decrementSlider,
                      ),
                      Expanded(
                        child: Slider(
                          value: sliderValue.toDouble(),
                          min: sliderMin.toDouble(),
                          max: sliderMax.toDouble(),
                          divisions: sliderMax - sliderMin,
                          label: sliderValue.toString(),
                          onChanged: _onSliderChanged,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.add),
                        onPressed: _incrementSlider,
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  const Text(
                    "CRITERIA",
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      _buildPhoto("assets/age.png", "Age", age.toDouble()),
                      _buildPhoto(
                          "assets/ruler.png", "Height", height.toDouble()),
                      _buildPhoto(
                          "assets/scale.png", "Weight", weight.toDouble()),
                      _buildPhoto(
                          "assets/jogging.png", "Activity", activityLevel),
                    ],
                  ),
                  SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedGender = 'Male';
                          });
                          _updateUserData();
                        },
                        child: Icon(
                          Icons.male,
                          color: _selectedGender == 'Male'
                              ? Colors.blue
                              : Colors.black,
                          size: 32,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedGender = 'Female';
                          });
                          _updateUserData();
                        },
                        child: Icon(
                          Icons.female,
                          color: _selectedGender == 'Female'
                              ? Colors.pink
                              : Colors.black,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Color.fromARGB(255, 133, 202, 225),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 133, 202, 225),
              ),
              onPressed: () {
                _tabController.animateTo(1);
              },
              child: const Text('NEXT'),
            ),
          ],
        ),
      ),
    );
  }

  int _calculateWaterIntake() {
    double basicWaterIntake = weight * 30; 

    double activityWaterIntake =
        weight * 12.5 * activityLevel; 

    double heightFactor = 1.0 + ((height - 170) / 10) * 0.05;

    double genderFactor = (_selectedGender == 'Male') ? 1.1 : 1.0;

    double ageFactor = (age < 30)
        ? 1.0
        : (age < 55)
            ? 0.95
            : 0.9;

    double totalWaterIntake = (basicWaterIntake + activityWaterIntake) *
        heightFactor *
        genderFactor *
        ageFactor;

    return totalWaterIntake.toInt();
  }

  Widget _buildWaterIntakePage() {
    int suggestedWaterIntake = _calculateWaterIntake();

    return Scaffold(
      backgroundColor: Color.fromARGB(255, 133, 202, 225),
      body: ListView(
        // ListView ekleniyor
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Önerilen su miktarını içeren widget
                Column(
                  children: [
                    Text(
                      'Your Recommended Daily Water Drink :',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color.fromARGB(255, 255, 255, 255)),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10),
                    Text(
                      '$suggestedWaterIntake ml',
                      style: TextStyle(fontSize: 24),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                // Fotoğraf
                Column(
                  children: [
                    SizedBox(
                        height:
                            60), 
                    Image.asset(
                      'assets/infoglass.png',
                      width: 200,
                      height: 200,
                    ),
                  ],
                ),
                SizedBox(height: 20),
                // Diğer widget'lar
                Text(
                  'Choose your daily amount of water',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Text(
                  '$targetWaterIntake ml',
                  style: TextStyle(fontSize: 32),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(Icons.remove),
                      onPressed: () {
                        setState(() {
                          if (targetWaterIntake > 1500) {
                            targetWaterIntake -= 100;
                            _onWaterSliderChanged(targetWaterIntake.toDouble());
                          }
                        });
                      },
                    ),
                    Expanded(
                      child: Slider(
                        value: targetWaterIntake.toDouble(),
                        min: 1500,
                        max: 15000,
                        divisions: 135,
                        label: targetWaterIntake.toString(),
                        onChanged: _onWaterSliderChanged,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add),
                      onPressed: () {
                        setState(() {
                          if (targetWaterIntake < 15000) {
                            targetWaterIntake += 1;
                            _onWaterSliderChanged(targetWaterIntake.toDouble());
                          }
                        });
                      },
                    ),
                  ],
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 133, 202, 225),
                  ),
                  onPressed: _onSaveButtonPressed,
                  child: Text(
                    'Save',
                    style: TextStyle(
                      fontSize: 22,
                      color: Color.fromARGB(255, 255, 255, 255),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto(String imagePath, String text, double currentValue) {
    String valueText = "";
    if (text == "Age") {
      valueText = "$age";
    } else if (text == "Height") {
      valueText = "$height cm";
    } else if (text == "Weight") {
      valueText = "$weight kg";
    } else if (text == "Activity") {
      valueText = "$activityLevel";
    }

    return GestureDetector(
      onTap: () => _onIconTap(text),
      child: Column(
        children: [
          Image.asset(
            imagePath,
            width: 60,
            height: 60,
          ),
          SizedBox(height: 8),
          Text(
            text,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(
            valueText,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
