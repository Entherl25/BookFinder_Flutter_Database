// Import necessary packages
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:bookfinder/firebase_options.dart'; // You will need to generate this file

// Import providers
import 'package:bookfinder/providers/auth_provider.dart';
import 'package:bookfinder/providers/author_provider.dart';
import 'package:bookfinder/providers/favorites_provider.dart';
import 'package:bookfinder/providers/editions_provider.dart';
import 'package:bookfinder/providers/settings_provider.dart';
import 'package:bookfinder/providers/subject_provider.dart';
import 'package:bookfinder/providers/search_provider.dart';
import 'package:bookfinder/providers/work_detail_provider.dart';

// Import the main screen
import 'package:bookfinder/screens/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // Correctly references the generated file
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // MultiProvider sets up all the providers for the app's state management
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => AuthorProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => EditionsProvider()),
        ChangeNotifierProvider(create: (_) => SubjectProvider()),
        ChangeNotifierProvider(
          create: (context) => WorkDetailProvider(context.read<FavoritesProvider>()),
        ),
        ChangeNotifierProvider(
          create: (context) => SearchProvider(context.read<SettingsProvider>()),
        ),
      ],
      child: MaterialApp(
        title: 'Book Finder',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: HomeScreen(),
      ),
    );
  }
}