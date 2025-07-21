import 'package:flutter/material.dart';
import 'chatbot_page.dart';
import 'profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;
import 'package:flutter/animation.dart';
import 'code_gear_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:prepwise/theme_controller.dart';
import 'mock_interview_options_page.dart'; // Import the new page

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final String _prepwiseLogo = 'assets/logo.png'; // Make sure this asset exists

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userName = user?.displayName ?? 'User';
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmall = screenWidth < 400;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(_prepwiseLogo, width: 120, height: 120, fit: BoxFit.cover),
        ),
        actions: [
          // Fire streak symbol and value
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 4.0),
                child: Row(
                  children: [
                    Text('🔥', style: TextStyle(fontSize: 24)),
                    SizedBox(width: 2),
                    Text('5', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.deepPurple)),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.person, color: Colors.deepPurple, size: 28),
                tooltip: 'Profile',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProfilePage()),
                  );
                },
              ),
              IconButton(
                icon: Icon(Icons.settings, color: Colors.deepPurple, size: 28),
                tooltip: 'Settings',
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    builder: (context) {
                      return Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            SizedBox(height: 16),
                            ListTile(
                              leading: Icon(Icons.color_lens, color: Colors.deepPurple),
                              title: Text('Theme'),
                              onTap: () {
                                Navigator.pop(context);
                                showModalBottomSheet(
                                  context: context,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                                  ),
                                  builder: (context) {
                                    return Padding(
                                      padding: const EdgeInsets.all(24.0),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Theme Mode', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                          SizedBox(height: 16),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Column(
                                                children: [
                                                  IconButton(
                                                    icon: Icon(Icons.light_mode, color: Colors.amber),
                                                    tooltip: 'Light Mode',
                                                    onPressed: () {
                                                      themeModeNotifier.value = ThemeMode.light;
                                                      Navigator.pop(context);
                                                    },
                                                  ),
                                                  Text('Light', style: TextStyle(fontSize: 12)),
                                                ],
                                              ),
                                              SizedBox(width: 24),
                                              Column(
                                                children: [
                                                  IconButton(
                                                    icon: Icon(Icons.dark_mode, color: Colors.deepPurple),
                                                    tooltip: 'Dark Mode',
                                                    onPressed: () {
                                                      themeModeNotifier.value = ThemeMode.dark;
                                                      Navigator.pop(context);
                                                    },
                                                  ),
                                                  Text('Dark', style: TextStyle(fontSize: 12)),
                                                ],
                                              ),
                                              SizedBox(width: 24),
                                              Column(
                                                children: [
                                                  IconButton(
                                                    icon: Icon(Icons.brightness_auto, color: Colors.blueGrey),
                                                    tooltip: 'Default (Dark)',
                                                    onPressed: () {
                                                      themeModeNotifier.value = ThemeMode.dark;
                                                      Navigator.pop(context);
                                                    },
                                                  ),
                                                  Text('Default', style: TextStyle(fontSize: 12)),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                            ListTile(
                              leading: Icon(Icons.security, color: Colors.deepPurple),
                              title: Text('Security'),
                              onTap: () {
                                // Add security settings logic here
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ],
      ),
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? Color(0xFF181A20) : Colors.white,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? Color(0xFF23243A) : Colors.white,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Theme.of(context).brightness == Brightness.dark ? Colors.white54 : Colors.black54,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => ChatBotPage()));
          }
          // Add navigation for other tabs as needed
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Chatbot'),
          BottomNavigationBarItem(icon: Icon(Icons.business_center), label: 'Interview'),
        ],
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Move the card up and update text/button
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(isSmall ? 10 : 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFFE96C9),
                      Color(0xFFC933F6),
                      Color(0xFF8219EA),
                      Color(0xFF590AE1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ready to attend the mock interview?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 18, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)),
                          SizedBox(height: 8),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => MockInterviewOptionsPage()),
                        );
                      },
                      child: Text('Go', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 22),
            // Gauge and Quick Access Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gauge
               Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text('Interview Progress', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 18, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)),
                      SizedBox(height: 10),
                      _GaugeWidget(),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                // Quick Access
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quick Access', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 17, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => ChatBotPage()),
                                );
                              },
                              child: Container(
                                height: isSmall ? 60 : 70,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF23243A) : Colors.deepPurple.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    if (Theme.of(context).brightness != Brightness.dark)
                                      BoxShadow(
                                        color: Colors.deepPurple.shade50,
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.chat_bubble_outline, color: Colors.deepPurple, size: isSmall ? 22 : 28),
                                    SizedBox(height: 4),
                                    Text('Chatbot', style: TextStyle(fontSize: isSmall ? 11 : 13, fontWeight: FontWeight.w500, color: Colors.deepPurple)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                final prefs = await SharedPreferences.getInstance();
                                final username = prefs.getString('leetcode_username');
                                if (username == null) {
                                  // Show the CodeGearPage, which will prompt for username
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => CodeGearPage()),
                                  );
                                } else {
                                  // Go directly to CodeGearPage
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => CodeGearPage()),
                                  );
                                }
                              },
                              child: Container(
                                height: isSmall ? 60 : 70,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF23243A) : Color(0xFFFFE0F0), // Light pink in light, dark grey in dark
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.settings, color: Colors.pinkAccent, size: isSmall ? 22 : 28),
                                    SizedBox(height: 4),
                                    Text('Code Gear', style: TextStyle(fontSize: isSmall ? 11 : 13, fontWeight: FontWeight.w500, color: Colors.pinkAccent)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                // TODO: Resume action
                              },
                              child: Container(
                                height: isSmall ? 60 : 70,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF2D3A3C) : Color(0xFFE3F2FD), // mild blue for resume
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.description_outlined, color: Colors.blue[800], size: isSmall ? 26 : 32),
                                    SizedBox(height: 4),
                                    Text('Resume', style: TextStyle(fontSize: isSmall ? 13 : 15, fontWeight: FontWeight.bold, color: Colors.blue[800], letterSpacing: 0.5)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                // TODO: Analysis action
                              },
                              child: Container(
                                height: isSmall ? 60 : 70,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF3C2D1B) : Color(0xFFFFF8E1), // mild yellow for analysis
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.analytics_outlined, color: Color(0xFFB78F3A), size: isSmall ? 26 : 32),
                                    SizedBox(height: 4),
                                    Text('Analysis', style: TextStyle(fontSize: isSmall ? 13 : 15, fontWeight: FontWeight.bold, color: Color(0xFFB78F3A), letterSpacing: 0.5)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 22),
            // Reminders / Alerts
            Text('Reminders / Alerts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 17, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)),
            SizedBox(height: 10),
            _NotificationCard(
              icon: Icons.alarm,
              title: 'Upcoming Interview',
              subtitle: 'Tomorrow at 10:00 AM',
              color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF2D1B3C) : Colors.deepPurple.shade100, // much darker in dark mode
              iconColor: Colors.deepPurple,
              textColor: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
            ),
            SizedBox(height: 8),
            _NotificationCard(
              icon: Icons.check_circle_outline,
              title: 'Practice Session',
              subtitle: 'Completed 2 days ago',
              color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF1B3C2D) : Colors.green.shade100, // much darker in dark mode
              iconColor: Colors.green,
              textColor: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
            ),
            SizedBox(height: 8),
            _NotificationCard(
              icon: Icons.assignment,
              title: 'Resume Review',
              subtitle: 'Pending - Upload your latest resume',
              color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF3C1B2D) : Colors.pink.shade100,
              iconColor: Colors.pink,
              textColor: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
            ),
            SizedBox(height: 8),
            _NotificationCard(
              icon: Icons.school,
              title: 'Skill Assessment',
              subtitle: 'Take the new skill quiz',
              color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF1B2D3C) : Colors.blue.shade100,
              iconColor: Colors.blue,
              textColor: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
            ),
            SizedBox(height: 8),
            _NotificationCard(
              icon: Icons.notifications_active,
              title: 'Profile Incomplete',
              subtitle: 'Add more details to your profile',
              color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF3C2D1B) : Colors.orange.shade100,
              iconColor: Colors.orange,
              textColor: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _GaugeWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: CustomPaint(
        painter: _GradientArcPainter(
          progress: 0.7,
          isDark: Theme.of(context).brightness == Brightness.dark,
        ),
        child: Center(
          child: Text(
            '70%',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.deepPurple,
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientArcPainter extends CustomPainter {
  final double progress;
  final bool isDark;
  _GradientArcPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 8;
    final backgroundPaint = Paint()
      ..color = isDark ? Colors.grey.shade800 : Colors.grey.shade200
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    // Draw background circle (neutral, not gradient)
    canvas.drawCircle(center, radius, backgroundPaint);

    // Draw progress arc with gradient only
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: -math.pi / 2 + 2 * math.pi * progress,
      colors: isDark
          ? [
              Color(0xFFFE96C9), // light pink
              Color(0xFFC933F6), // magenta
              Color(0xFF8219EA), // deep purple
              Color(0xFF590AE1), // blue-violet
            ]
          : [
              Color(0xFF8219EA), // deep purple
              Color(0xFFC933F6), // magenta
              Color(0xFFFE96C9), // light pink
              Color(0xFF590AE1), // blue-violet
            ],
      stops: [0.0, 0.4, 0.7, 1.0],
    );
    final progressPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 12;

    double startAngle = -math.pi / 2;
    double sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _NotificationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color iconColor;
  final Color textColor;

  const _NotificationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.iconColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: iconColor, size: 28),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        subtitle: Text(subtitle, style: TextStyle(color: textColor)),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }
}
