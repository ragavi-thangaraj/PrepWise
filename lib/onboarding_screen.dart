import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentPage = 0;

  final List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      title: 'Welcome to PrepWise',
      description: 'Master your preparation with smart tools and insights. Your journey to success starts here!',
      image: Icons.auto_graph,
      gradient: LinearGradient(
        colors: [Color(0xFF6E40C9), Color(0xFF9F44D3), Color(0xFFFC6767)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _OnboardingPageData(
      title: 'Track Your Progress',
      description: 'Stay motivated by tracking your learning milestones and achievements with PrepWise.',
      image: Icons.track_changes,
      gradient: LinearGradient(
        colors: [Color(0xFF232526), Color(0xFF414345), Color(0xFF6E40C9)],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ),
    ),
    _OnboardingPageData(
      title: 'Join the Community',
      description: 'Connect, collaborate, and grow with fellow learners. PrepWise is your learning companion.',
      image: Icons.groups,
      gradient: LinearGradient(
        colors: [Color(0xFFFC6767), Color(0xFFEC008C), Color(0xFF6E40C9)],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ),
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      setState(() {
        _currentPage++;
      });
    }
  }

  void _goToSignup(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/signup');
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPage];
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: page.gradient,
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Spacer(flex: 2),
              // App logo
              Image.asset(
                'assets/logo.jpg',
                width: 100,
                height: 100,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 30),
              Text(
                'PrepWise',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  foreground: Paint()
                    ..shader = LinearGradient(
                      colors: [Colors.white, Colors.yellowAccent, Colors.purpleAccent],
                    ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 20),
              Text(
                page.title,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  page.description,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) => _buildDot(index)),
              ),
              SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.deepPurple,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: _currentPage == _pages.length - 1
                        ? () => _goToSignup(context)
                        : _nextPage,
                    child: Text(
                      _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 6),
      width: _currentPage == index ? 16 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? Colors.white : Colors.white38,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _OnboardingPageData {
  final String title;
  final String description;
  final IconData image;
  final Gradient gradient;

  _OnboardingPageData({
    required this.title,
    required this.description,
    required this.image,
    required this.gradient,
  });
}
