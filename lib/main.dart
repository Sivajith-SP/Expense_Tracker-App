import 'package:expense_tracker_app/core/constants/app_colors.dart';
import 'package:expense_tracker_app/core/constants/app_theme.dart';
import 'package:expense_tracker_app/providers/budget_provider.dart';
import 'package:expense_tracker_app/providers/expense_provider.dart';
import 'package:expense_tracker_app/providers/theme_provider.dart';
import 'package:expense_tracker_app/providers/user_provider.dart';
import 'package:expense_tracker_app/screens/Login_SignUp/forgot_password_screen.dart';
import 'package:expense_tracker_app/screens/Login_SignUp/login_screen.dart';
import 'package:expense_tracker_app/screens/Login_SignUp/signUp_screen.dart';
import 'package:expense_tracker_app/screens/add_expense/add_expense_screen.dart';
import 'package:expense_tracker_app/screens/home/home_screen.dart';
import 'package:expense_tracker_app/screens/onboarding/onboarding_screen.dart';
import 'package:expense_tracker_app/screens/search/search_screen.dart';
import 'package:expense_tracker_app/screens/settings/settings_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:firebase_core/firebase_core.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
GlobalKey<ScaffoldMessengerState>();

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName:".env");

  await Firebase.initializeApp(
    options:  FirebaseOptions(
      apiKey: dotenv.env['FIREBASE_API_KEY']!,
      appId: dotenv.env['FIREBASE_APP_ID']!,
      messagingSenderId: dotenv.env['FIREBASE_MESSAGING_SENDER_ID']!,
      projectId: dotenv.env['FIREBASE_PROJECT_ID']!,
    ),
  );

  // SystemChrome.setSystemUIOverlayStyle(
  //   const SystemUiOverlayStyle(
  //     statusBarColor: Colors.black,
  //     statusBarIconBrightness: .light,
  //   )
  // );


  runApp(
    Sizer(
      builder: (context, orientation, screenType) {

        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_)=>BudgetProvider()),
            ChangeNotifierProvider(create: (_)=>ExpenseProvider()),
            ChangeNotifierProvider(create: (_)=>UserProvider()),
            ChangeNotifierProvider(create: (_)=>ThemeProvider()),
          ],
          child: ExpenseApp(),
        );
      },
    ),
  );
}

class ExpenseApp extends StatelessWidget {
  const ExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
      themeMode: themeProvider.themeMode,
      theme:AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home:  OnboardingGate(),
      routes: {
        "/home":(context)=>MainLayout(),
        "/login": (context) => const LoginScreen(),
        "/signup": (context) => const SignUpScreen(),
        "/forgotPassword": (context) => const ForgotPasswordScreen(),
      },
    );
  }
}


class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  final List<Widget> _screens = [
    HomeScreen(),
    AddExpenseScreen(),
    SearchScreen(),
    SettingsScreen(),
  ];

  void onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: Stack(
        children: [
          //Main Content
          _screens[_selectedIndex],
          // FADE OVERLAY
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Theme.of(context).cardColor.withValues(alpha: 0.0),
                      Theme.of(context).cardColor.withValues(alpha: 0.9),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)],
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: GNav(
                selectedIndex: _selectedIndex,
                onTabChange: onItemTapped,
                gap: 8,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),

                // COLORS
                color: Colors.grey,
                activeColor: AppColors.primary,
                tabBackgroundColor: AppColors.primary.withValues(alpha: 0.1),

                tabs: const [
                  GButton(icon: Icons.home, text: 'Home'),
                  GButton(icon: Icons.add, text: 'Add'),
                  GButton(icon: Icons.search_rounded, text: 'Search'),
                  GButton(icon: Icons.settings, text: 'Settings'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

//AuthWrapper
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const MainLayout(); // user logged in
        }

        return const LoginScreen(); // user logged out
      },
    );
  }
}

class OnboardingGate extends StatelessWidget {
  const OnboardingGate({super.key});

  Future<bool> _seenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("seenOnboarding") ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _seenOnboarding(),
      builder: (context, snapshot) {
        // loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final seen = snapshot.data ?? false;

        if (seen) {
          return const AuthWrapper();   // ✅ your existing logic
        } else {
          return const OnboardingScreen(); // 👈 show onboarding first time
        }
      },
    );
  }
}