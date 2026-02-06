import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';

import '../../dashboard/dashboard_screen.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final introKey = GlobalKey<IntroductionScreenState>();

  void _onIntroEnd(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
    );
  }

  Widget _buildImage(String assetName, [double width = 300]) {
    return Image.asset('assets/images/$assetName', width: width);
  }

  @override
  Widget build(BuildContext context) {
    const bodyStyle = TextStyle(fontSize: 18);

    const pageDecoration = PageDecoration(
      titleTextStyle: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
      bodyTextStyle: bodyStyle,
      pageColor: Colors.white,
      imagePadding: EdgeInsets.zero,
    );

    return IntroductionScreen(
      key: introKey,
      globalBackgroundColor: Colors.white,
      showSkipButton: true,
      skip: const Text('Skip'),
      next: const Icon(Icons.arrow_forward),
      done: const Text('Done'),
      onDone: () => _onIntroEnd(context),
      onSkip: () => _onIntroEnd(context),

      pages: [
        PageViewModel(
          title: "Manage Insurance Claims",
          body: "Submit your claim quickly and track approval status in real time without paperwork hassles",
          image: _buildImage('img2.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Medical Benefits",
          body: "Manage hospital bills, medicines, and treatments with complete coverage and easy documentation",
          image: _buildImage('img3.png'),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: "Family Protection",
          body: "Secure your loved ones with health coverage, financial safety, and stress-free claim support",
          image: _buildImage('img1.png'),
          decoration: pageDecoration,
        ),
      ],

      dotsDecorator: const DotsDecorator(
        size: Size(10, 10),
        activeSize: Size(22, 10),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(25)),
        ),
      ),

      controlsPadding: kIsWeb
          ? const EdgeInsets.all(12)
          : const EdgeInsets.fromLTRB(8, 4, 8, 4),
    );
  }
}
