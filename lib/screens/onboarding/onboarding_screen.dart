import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_colors.dart';
import '../../main.dart';


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool isLastPage = false;

  final List<Map<String, String>> data = [
    {
      "title": "Track Every Expense",
      "subtitle": "Stay in control of your daily spending effortlessly",
      "lottie": "animations/expense.json",
    },
    {
      "title": "Smart Insights",
      "subtitle": "Understand where your money goes",
      "lottie": "animations/analytics.json",
    },
    {
      "title": "Save More",
      "subtitle": "Build better financial habits easily",
      "lottie": "animations/savings.json",
    },
  ];

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("seenOnboarding", true);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthWrapper()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
              Colors.black,
              Colors.grey.shade900,
            ]
                : [
              Colors.white,
              const Color(0xFFF5F7FA),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // TOP BAR
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 60),
                    TextButton(
                      onPressed: completeOnboarding,
                      child: Text(
                        "Skip",
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                      ),
                    ),
                  ],
                ),

                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: data.length,
                    onPageChanged: (index) {
                      setState(() {
                        isLastPage = index == data.length - 1;
                      });
                    },
                    itemBuilder: (context, index) {
                      final item = data[index];

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          //  LOTTIE ANIMATION
                          Lottie.asset(
                            item["lottie"]!,
                            height: 260,
                            repeat: true,
                          ),

                          const SizedBox(height: 100),

                          // TITLE
                          Text(
                            item["title"]!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // SUBTITLE
                          Text(
                            item["subtitle"]!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.7),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // INDICATOR
                SmoothPageIndicator(
                  controller: _controller,
                  count: data.length,
                  effect: ExpandingDotsEffect(
                    activeDotColor: AppColors.primary,
                    dotHeight: 6,
                    dotWidth: 6,
                  ),
                ),

                const SizedBox(height: 80),

                // BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (isLastPage) {
                        completeOnboarding();
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      isLastPage ? "Get Started" : "Next",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}