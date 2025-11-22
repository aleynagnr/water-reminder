import 'package:flutter/material.dart';
import 'package:waterrem/pages/Home.dart';
import 'package:waterrem/pages/SettingsPage.dart';
import 'package:waterrem/pages/Statistics.dart';
import 'package:waterrem/pages/reminder.dart';
import 'package:waterrem/pages/DarkModeNotifier.dart';
import 'package:provider/provider.dart';
class BottomBar extends StatefulWidget {
  const BottomBar({
    super.key,
  });

  @override
  State<BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> {
  @override
  Widget build(BuildContext context) {
        final darkModeNotifier = Provider.of<DarkModeNotifier>(context);
    
    double screenHeight = MediaQuery.of(context).size.height;
    // ignore: deprecated_member_use
    double textScaleFactor = MediaQuery.of(context).textScaleFactor;
    return BottomAppBar(
              color:  darkModeNotifier.isDarkMode
                      
                        ?  Color.fromRGBO(35, 62, 72, 0.913)
                        : Color.fromARGB(255, 133, 202, 225),
      elevation: 10,
      height: screenHeight / 14,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround, 
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          buildIconButton(
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) =>  Statistics()));
            },
            icon: Icons.water_drop,
                     color: darkModeNotifier.isDarkMode
                        ?   Color.fromRGBO(29, 40, 69, 0.91)
                        : Color.fromARGB(255, 255, 255, 255),
            screenHeight: screenHeight,
            textScaleFactor: textScaleFactor,
          ),
          buildIconButton(
            onPressed: () {
              Navigator.push(
                  context, MaterialPageRoute(builder: (context) => Home()));
            },
            icon: Icons.home,
                     color: darkModeNotifier.isDarkMode
                        ?   Color.fromRGBO(29, 40, 69, 0.91)
                        : Color.fromARGB(255, 255, 255, 255),
            screenHeight: screenHeight,
            textScaleFactor: textScaleFactor,
          ),
          buildIconButton(
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => ReminderSettings()));
            },
            icon: Icons.alarm,
                     color: darkModeNotifier.isDarkMode
                        ?   Color.fromRGBO(29, 40, 69, 0.91)
                        : Color.fromARGB(255, 255, 255, 255),
            screenHeight: screenHeight,
            textScaleFactor: textScaleFactor,
          ),
          buildIconButton(
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => SettingsPage()));
            },
            icon: Icons.settings,
                     color: darkModeNotifier.isDarkMode
                        ?  Color.fromRGBO(29, 40, 69, 0.91)
                        : Color.fromARGB(255, 255, 255, 255),
            screenHeight: screenHeight,
            textScaleFactor: textScaleFactor,
          ),

        ],
      ),
    );
  }

  Widget buildIconButton({
    required void Function() onPressed,
    required IconData icon,
    required Color color,
    required double screenHeight,
    required double textScaleFactor,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: screenHeight / 25,
          ),
        ],
      ),
    );
  }
}
