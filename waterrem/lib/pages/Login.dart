import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:waterrem/pages/Home.dart';
import 'package:waterrem/pages/SignUp.dart';
import 'package:waterrem/pages/ForgotPassword.dart';

class Login extends StatefulWidget {
  const Login({Key? key}) : super(key: key);

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool passwordVisibility = false;
  List<bool> _selections = [true, false]; // To keep track of selected button

  Future<void> _createAccount(BuildContext context) async {
    try {
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      var user = userCredential.user;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Account created with ${user!.email}!')));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Home()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create account: $e')));
    }
  }

  Future<void> _signInWithEmailAndPassword(BuildContext context) async {
    try {
      final UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      var user = userCredential.user;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Login with ${user!.email}!')));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Home()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Login failed: $e')));
    }
  }

@override
Widget build(BuildContext context) {
  return WillPopScope(
    onWillPop: () async => false, // Geri tuşuna basıldığında hiçbir şey yapma
    child: Scaffold(
      backgroundColor: Color.fromARGB(255, 133, 202, 225),
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 133, 202, 225),
        elevation: 0,
        title: Column(
          children: [
            ToggleButtons(
              borderRadius: BorderRadius.circular(30.0),
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text('Login', style: TextStyle(color: Color(0xFF06005D))),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text('Sign Up', style: TextStyle(color: Color(0xFF06005D))),
                ),
              ],
              isSelected: _selections,
              fillColor: const Color.fromARGB(255, 255, 255, 255),
              selectedColor: Colors.white,
              color: Colors.white,
              onPressed: (int index) {
                setState(() {
                  for (int buttonIndex = 0;
                      buttonIndex < _selections.length;
                      buttonIndex++) {
                    _selections[buttonIndex] = buttonIndex == index;
                  }
                });
                if (index == 0) {

                } else if (index == 1) {
                  // Sign Up button pressed
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => SignUp()),
                  );
                }
              },
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox(height: 20),
                Icon(
                  Icons.water_drop,
                  size: 100,
                  color: Colors.white,
                ),
                SizedBox(height: 20.0),
                Text(
                  'LOGIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 40),
                TextField(
                  controller: emailController,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Email',
                    labelStyle: TextStyle(color: Colors.white),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 30.0),
                TextField(
                  controller: passwordController,
                  style: TextStyle(color: Colors.white),
                  obscureText: !passwordVisibility,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    labelStyle: TextStyle(color: Colors.white),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        passwordVisibility
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          passwordVisibility = !passwordVisibility;
                        });
                      },
                    ),
                  ),
                ),
                SizedBox(height: 45.0),
                ElevatedButton(
                  onPressed: () => _signInWithEmailAndPassword(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                  ),
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(vertical: 12.0, horizontal: 50.0),
                    child: Text(
                      'Login',
                      style: TextStyle(
                         fontSize: 15,
                         color: Color(0xFF143466)),
                    ),
                  ),
                ),
                SizedBox(height: 200.0),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ForgotPassword()),
                    );
                  },
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle (
                      fontSize: 18,
                      color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}
