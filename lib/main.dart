import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:omni_play_app/screens/books_screen.dart';
import 'package:omni_play_app/screens/favorite_screen.dart';
import 'package:omni_play_app/screens/games_screen.dart';
import 'package:omni_play_app/screens/home_screen.dart';
import 'package:omni_play_app/screens/loading_screen.dart';
import 'package:omni_play_app/screens/community_screen.dart';
import 'package:omni_play_app/screens/movie_screen.dart';
import 'package:omni_play_app/screens/auth_screen.dart';
import 'package:omni_play_app/widgets/navigation_menus/bottom_bar.dart';
import 'package:omni_play_app/widgets/navigation_menus/category_bar.dart';
import 'package:omni_play_app/widgets/loading_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: FutureBuilder(
        // Forces the loading screen for 2 seconds
        future: Future.delayed(const Duration(seconds: 2)),
        builder: (context, timerSnapshot) {
          if (timerSnapshot.connectionState == ConnectionState.waiting) {
            return const LoadingScreen();
          }

          return StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, authSnapshot) {
              if (authSnapshot.connectionState == ConnectionState.waiting) {
                return const LoadingScreen();
              }
              if (authSnapshot.hasData) {
                return const StartScreen();
              }
              return const AuthScreen();
            },
          );
        },
      ),
    );
  }
}

// Ensure this class exists in main.dart
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => StartScreenState();
}

class StartScreenState extends State<StartScreen> {
  int selectedScreen = 0;
  int selectedCategoryScreen = -1;
  bool isLoading = false;

  final List<Widget> screens = [
    HomeScreen(),
    FavoriteScreen(),
    CommunityScreen()
  ];

  Future<void> onSelectedScreen(int index) async {
    setState(() => isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      selectedScreen = index;
      isLoading = false;
    });
  }

  Future<void> onSelectedCategoryScreen(int index) async {
    setState(() => isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      selectedCategoryScreen = index;
      isLoading = false;
    });
    if (index == 0) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const MoviesScreen()));
    } else if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesScreen()));
    } else if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const BooksScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.black,
            title: const Text('OmniPlay', style: TextStyle(fontWeight: FontWeight.bold)),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: CategoryBar(
                selectedCategory: selectedCategoryScreen,
                onTap: onSelectedCategoryScreen,
              ),
            ),
          ),
          body: screens[selectedScreen],
          bottomNavigationBar: BottomBar(
            selectedScreen: selectedScreen,
            onTap: onSelectedScreen,
          ),
        ),
        if (isLoading) const LoadingOverlay(),
      ],
    );
  }
}