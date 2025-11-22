import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:waterrem/pages/Login.dart';
import 'package:waterrem/pages/info.dart';


class SignUp extends StatefulWidget {
  const SignUp({Key? key}) : super(key: key);

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  bool passwordVisibility = false;

  List<bool> _selections = [false, true];

  void _togglePasswordVisibility() {
    setState(() {
      passwordVisibility = !passwordVisibility;
    });
  }
  bool isStrongPassword(String password) {
  // En az 8 karakter
  if (password.length < 8) {
    return false;
  }

  // En az bir büyük harf kontrolü
  if (!password.contains(RegExp(r'[A-Z]'))) {
    return false;
  }

  // En az bir küçük harf kontrolü
  if (!password.contains(RegExp(r'[a-z]'))) {
    return false;
  }

  // En az bir rakam kontrolü
  if (!password.contains(RegExp(r'[0-9]'))) {
    return false;
  }

  // En az bir sembol kontrolü
  if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
    return false;
  }

  return true;
}

 Future<void> _createAccount(BuildContext context) async {
  String email = emailController.text.trim();
  String password = passwordController.text.trim();
  String confirmPassword = confirmPasswordController.text.trim();

  if (password != confirmPassword) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Passwords do not match. Please try again.'),
    ));
    return;
  }

  if (!isStrongPassword(password)) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Password must contain at least 8 characters including at least one uppercase letter, one lowercase letter, one digit, and one special character.'),
    ));
    return;
  }

  try {
    final UserCredential userCredential =
        await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    var user = userCredential.user;

    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Account created with ${user!.email}!')));

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => Info()),
    );
  } catch (e) {
    if (e is FirebaseAuthException) {
      if (e.code == 'email-already-in-use') {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                'This email is already in use. Please try another email.')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create account: $e')));
      }
    }
  }
}
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Color.fromARGB(255, 133, 202, 225),
    appBar: AppBar(
      backgroundColor:Color.fromARGB(255, 133, 202, 225),
      elevation: 0,
      title: Column(
        children: [
          ToggleButtons(
            borderRadius: BorderRadius.circular(30.0),
            children: <Widget>[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Text('Login', style: TextStyle(color:Color(0xFF06005D))),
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
                for (int buttonIndex = 0; buttonIndex < _selections.length; buttonIndex++) {
                  _selections[buttonIndex] = buttonIndex == index;
                }
              });
              if (index == 0) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => Login()),
                );
              }
            },
          ),
        ],
      ),
      centerTitle: true,
    ),
    body: SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.water_drop,
                size: 100,
                color: Colors.white,
              ),
              SizedBox(height: 20.0),
              Text(
                'SIGN UP',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextField(
                controller: emailController,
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
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20.0),
              TextField(
                controller: passwordController,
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
                      passwordVisibility ? Icons.visibility : Icons.visibility_off,
                      color: Colors.grey,
                    ),
                    onPressed: _togglePasswordVisibility,
                  ),
                ),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20.0),
              TextField(
                controller: confirmPasswordController,
                obscureText: !passwordVisibility,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  labelStyle: TextStyle(color: Colors.white),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      passwordVisibility ? Icons.visibility : Icons.visibility_off,
                      color: Colors.grey,
                    ),
                    onPressed: _togglePasswordVisibility,
                  ),
                ),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20.0),
              ElevatedButton(
                onPressed: () => _createAccount(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 50.0),
                  child: Text(
                    'CREATE ACCOUNT',
                    style: TextStyle(color: Color(0xFF143466)),
                  ),
                ),
              ),
              SizedBox(height: 20.0),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => Login()),
                  );
                },
                child: Text(
                  'Already have an account? Login',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
}


