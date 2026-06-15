class OnboardingData {

  final String title;
  final String description;
  final String image;

  OnboardingData({
    required this.title,
    required this.description,
    required this.image,
  });
}

List<OnboardingData> onboardingItems = [

  OnboardingData(
    title: "AI Emergency Support",
    description:
        "Smart AI detects accidents and provides instant emergency assistance anytime.",
    image: "assets/images/onboarding1.jpeg",
  ),

  OnboardingData(
    title: "Live Location Tracking",
    description:
        "Share your live location with emergency contacts and rescue teams instantly.",
    image: "assets/images/onboarding2.jpeg",
  ),

  OnboardingData(
    title: "Offline SOS System",
    description:
        "Even without internet, RoadSoS AI can send emergency alerts using nearby devices.",
    image: "assets/images/onboarding3.jpeg",
  ),

];