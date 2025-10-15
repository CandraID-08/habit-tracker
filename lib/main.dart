import 'package:flutter/material.dart';
import 'package:habittracker/database/habit_database.dart';
// import 'package:habittracker/theme/light_mode.dart';
// import 'package:habittracker/theme/dark_mode.dart';
import 'package:habittracker/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'home_page.dart';


void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  // initialize database
  await HabitDatabase.initialize();
  await HabitDatabase().savefirstLaunchDate();

  
  runApp(
    // const MyApp()
    // ChangeNotifierProvider(
    // create: (context) => ThemeProvider(),
    // child: const MyApp()
    // ),
    MultiProvider(providers: [
      // habit provider
      ChangeNotifierProvider(create: (context) => HabitDatabase()),

      //theme provider
      ChangeNotifierProvider(create: (context) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
      theme: Provider.of<ThemeProvider>(context).themeData,
    );
  }
}


