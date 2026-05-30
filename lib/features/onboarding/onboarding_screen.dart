import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glowing_button.dart';
import '../auth/login_screen.dart';
import 'onboarding_data.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() =>
      _OnboardingScreenState();
}

class _OnboardingScreenState
    extends State<OnboardingScreen> {

  final PageController _pageController =
      PageController();

  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [

              Expanded(
                child: PageView.builder(
                  controller: _pageController,

                  itemCount: onboardingItems.length,

                  onPageChanged: (index) {
                    setState(() {
                      currentIndex = index;
                    });
                  },

                  itemBuilder: (context, index) {

                    final item =
                        onboardingItems[index];

                    return Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      children: [

                        Image.asset(
                          item.image,
                          height: 320,
                        ),

                        const SizedBox(height: 40),

                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight:
                                FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 18),

                        Text(
                          item.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: List.generate(
                  onboardingItems.length,
                  (index) {

                    bool isActive =
                        currentIndex == index;

                    return AnimatedContainer(
                      duration:
                          const Duration(
                        milliseconds: 300,
                      ),

                      margin:
                          const EdgeInsets.symmetric(
                        horizontal: 5,
                      ),

                      height: 10,

                      width: isActive ? 28 : 10,

                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.red
                            : Colors.white24,

                        borderRadius:
                            BorderRadius.circular(
                          20,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 40),

              GlowingButton(
                text: currentIndex ==
                        onboardingItems.length - 1
                    ? "Get Started"
                    : "Next",

                onTap: () {

                  if (currentIndex ==
                      onboardingItems.length - 1) {

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const LoginScreen(),
                      ),
                    );

                  } else {

                    _pageController.nextPage(
                      duration:
                          const Duration(
                        milliseconds: 400,
                      ),
                      curve: Curves.easeInOut,
                    );
                  }
                },
              ),

              const SizedBox(height: 20),

            ],
          ),
        ),
      ),
    );
  }
}