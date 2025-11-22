import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:waterrem/pages/DarkModeNotifier.dart';
import 'package:waterrem/pages/Home.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({Key? key}) : super(key: key);

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  int _age = 25;
  int _activityLevel = 3;
  String _selectedGender = 'Male'; // Default gender

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadUserDataFromFirestore(FirebaseAuth.instance.currentUser!.uid);
  }

  Future<void> _loadUserDataFromFirestore(String userId) async {
    try {
      final userData = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (userData.exists) {
        final data = userData.data()!;
        setState(() {
          _heightController.text = (data['height'] ?? 0).toString();
          _weightController.text = (data['weight'] ?? 0.0).toString();
          _targetController.text =
              (data['targetWaterIntake'] ?? 0.0).toString();
          _age = data['age'] ?? 25;
          _activityLevel = data['activityLevel'] ?? 3;
          _selectedGender = data['gender'] ?? 'Male';
        });
      } else {
        print('User data not found in Firestore');
      }
    } catch (e) {
      print('Error loading user data from Firestore: $e');
    }
  }

  Future<void> _saveData() async {
    final weight = double.tryParse(_weightController.text) ?? 0.0;
    final height = int.tryParse(_heightController.text) ?? 0;
    final target = double.tryParse(_targetController.text);

    if (weight >= 40 &&
        weight <= 150 &&
        height >= 150 &&
        height <= 200 &&
        target != null) {
      await _saveUserDataToFirestore(
        userId: FirebaseAuth.instance.currentUser!.uid,
        age: _age,
        height: height,
        weight: weight,
        targetWaterIntake: target.toInt(),
        activityLevel: _activityLevel, // Save activity level as int
        gender: _selectedGender, // Save gender
      );

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Settings saved.'),
      ));

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please fill all fields correctly.'),
      ));
    }
  }

  Future<void> _saveUserDataToFirestore({
    required String userId,
    required int age,
    required int height,
    required double weight,
    required int targetWaterIntake,
    required int activityLevel,
    required String gender,
  }) async {
    try {
      final userDocRef =
          FirebaseFirestore.instance.collection('users').doc(userId);
      final userDoc = await userDocRef.get();

      if (userDoc.exists) {
        final existingData = userDoc.data()!;
        final updatedData = {
          ...existingData,
          'age': age,
          'height': height,
          'weight': weight,
          'targetWaterIntake': targetWaterIntake,
          'activityLevel': activityLevel,
          'gender': gender, // Add gender to existing data
        };

        await userDocRef.set(updatedData);
      } else {
        await userDocRef.set({
          'age': age,
          'height': height,
          'weight': weight,
          'targetWaterIntake': targetWaterIntake,
          'activityLevel': activityLevel,
          'gender': gender, // Add gender to new data
        });
      }

      print('User data saved successfully');
      _loadUserDataFromFirestore(userId); // Load updated user data
    } catch (e) {
      print('Error saving user data: $e');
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
          'ACCOUNT DETAILS',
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
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (_selectedGender == 'Female')
                  CircleAvatar(
                    radius: 70,
                    backgroundImage:
                        AssetImage('assets/woman.png'), // Kız profil fotoğrafı
                  ),
                if (_selectedGender == 'Male')
                  CircleAvatar(
                    radius: 70,
                    backgroundImage:
                        AssetImage('assets/man.png'), // Erkek profil fotoğrafı
                  ),
                SizedBox(height: 16),
                               buildBox(
                  context,
                  'Gender',
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedGender = 'Male';
                            });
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
                  ),
                ),
                  buildBox(
                  context,
                  'Target Water Intake',
                  Expanded(
                    child: TextFormField(
                      controller: _targetController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                buildBox(
                  context,
                  'Weight',
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        fillColor: Color.fromARGB(5, 5, 5, 7),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                buildBox(
                  context,
                  'Height',
                  Expanded(
                    child: TextFormField(
                      controller: _heightController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                buildBox(
                  context,
                  'Age',
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    decoration: BoxDecoration(
                      color: darkModeNotifier.isDarkMode
                          ? Color.fromRGBO(35, 62, 72, 0.913)
                          : Color.fromARGB(255, 133, 202, 225),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButton<int>(
                      value: _age,
                      onChanged: (int? newValue) {
                        setState(() {
                          _age = newValue!;
                        });
                      },
                      dropdownColor: darkModeNotifier.isDarkMode
                          ?Color.fromRGBO(35, 62, 72, 0.913)
                          : Color.fromARGB(255, 133, 202, 225),
                      items: List.generate(100, (index) => index + 1)
                          .map<DropdownMenuItem<int>>(
                              (int value) => DropdownMenuItem<int>(
                                    value: value,
                                    child: Text(
                                      value.toString(),
                                      style: TextStyle(
                                        color: darkModeNotifier.isDarkMode
                                            ? const Color.fromARGB(255, 178, 178, 178)
                                            : Color.fromARGB(255, 255, 255, 255)
                                      ),
                                    ),
                                  ))
                          .toList(),
                    ),
                  ),
                ),
buildBox(
  context,
  'Activity Level',
  Expanded(
    child: DropdownButton<int>(
      value: _activityLevel,
      onChanged: (int? newValue) {
        setState(() {
          _activityLevel = newValue!;
        });
      },
      dropdownColor: darkModeNotifier.isDarkMode
          ? Color.fromRGBO(35, 62, 72, 0.913)
          : Color.fromARGB(255, 133, 202, 225),
      items: [
        DropdownMenuItem(
          value: 1,
          child: Text(
            'Low',
            style: TextStyle(
              color: darkModeNotifier.isDarkMode ? const Color.fromARGB(255, 178, 178, 178) : const Color.fromARGB(255, 255, 255, 255),
            ),
          ),
        ),
        DropdownMenuItem(
          value: 2,
          child: Text(
            'Medium',
            style: TextStyle(
              color: darkModeNotifier.isDarkMode ?const Color.fromARGB(255, 178, 178, 178) : const Color.fromARGB(255, 255, 255, 255),
            ),
          ),
        ),
        DropdownMenuItem(
          value: 3,
          child: Text(
            'High',
            style: TextStyle(
              color: darkModeNotifier.isDarkMode ?const Color.fromARGB(255, 178, 178, 178) : const Color.fromARGB(255, 255, 255, 255),
            ),
          ),
        ),
      ],
    ),
  ),
),

                SizedBox(height: 16),
          ElevatedButton(
                  style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 255, 255, 255), ),
            onPressed: _saveData,
            child: Text('Save',     
                           style: TextStyle(
                         fontSize: 22,
                         color: Color.fromARGB(255, 133, 202, 225),  ),
                    ),
          ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBox(BuildContext context, String label, Widget child) {
    final darkModeNotifier = Provider.of<DarkModeNotifier>(context);
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: darkModeNotifier.isDarkMode
            ? Color.fromRGBO(35, 62, 72, 0.913)// Box color for dark mode
            : Color.fromARGB(255, 133, 202, 225), // Box color for light mode
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: darkModeNotifier.isDarkMode
                  ? Color.fromRGBO(145, 145, 145, 0.91)
                  : Color.fromARGB(255, 255, 255, 255),
            ),
          ),
          SizedBox(width: 16), // Add some space between label and input field
          child,
        ],
      ),
    );
  }
}
