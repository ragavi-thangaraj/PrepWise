import 'package:flutter/material.dart';
import 'chatbot_page.dart';
import 'profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;
import 'package:flutter/animation.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isDark = false;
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
        backgroundColor: _isDark ? Colors.black : Colors.white,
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
                    Text('5', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: _isDark ? Colors.white : Colors.deepPurple)),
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
                icon: Icon(_isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.deepPurple, size: 28),
                tooltip: _isDark ? 'Light Mode' : 'Dark Mode',
                onPressed: () {
                  setState(() => _isDark = !_isDark);
                },
              ),
            ],
          ),
        ],
      ),
      backgroundColor: _isDark ? Color(0xFF181A20) : Colors.white,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: _isDark ? Color(0xFF23243A) : Colors.white,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: _isDark ? Colors.white54 : Colors.black54,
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
                          Text('Ready to attend the mock interview?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 18, color: _isDark ? Colors.white : Colors.black)),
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
                      onPressed: () {},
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
                      Text('Interview Progress', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 18, color: _isDark ? Colors.white : Colors.black)),
                      SizedBox(height: 10),
                      _GaugeWidget(isDark: _isDark),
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
                      Text('Quick Access', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 17, color: _isDark ? Colors.white : Colors.black)),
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
                                  color: _isDark ? Color(0xFF23243A) : Colors.deepPurple.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    if (!_isDark)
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
                            child: Container(
                              height: isSmall ? 60 : 70,
                              decoration: BoxDecoration(
                                color: _isDark ? Color(0xFF23243A) : Color(0xFFFFE0F0), // Light pink in light, dark grey in dark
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
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: isSmall ? 60 : 70,
                              decoration: BoxDecoration(
                                color: _isDark ? Color(0xFF23243A) : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              height: isSmall ? 60 : 70,
                              decoration: BoxDecoration(
                                color: _isDark ? Color(0xFF23243A) : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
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
            Text('Reminders / Alerts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 17, color: _isDark ? Colors.white : Colors.black)),
            SizedBox(height: 10),
            _NotificationCard(
              icon: Icons.alarm,
              title: 'Upcoming Interview',
              subtitle: 'Tomorrow at 10:00 AM',
              color: _isDark ? Color(0xFF2D1B3C) : Colors.deepPurple.shade100, // much darker in dark mode
              iconColor: Colors.deepPurple,
              textColor: _isDark ? Colors.white : Colors.black,
            ),
            SizedBox(height: 8),
            _NotificationCard(
              icon: Icons.check_circle_outline,
              title: 'Practice Session',
              subtitle: 'Completed 2 days ago',
              color: _isDark ? Color(0xFF1B3C2D) : Colors.green.shade100, // much darker in dark mode
              iconColor: Colors.green,
              textColor: _isDark ? Colors.white : Colors.black,
            ),
            SizedBox(height: 8),
            _NotificationCard(
              icon: Icons.assignment,
              title: 'Resume Review',
              subtitle: 'Pending - Upload your latest resume',
              color: _isDark ? Color(0xFF3C1B2D) : Colors.pink.shade100,
              iconColor: Colors.pink,
              textColor: _isDark ? Colors.white : Colors.black,
            ),
            SizedBox(height: 8),
            _NotificationCard(
              icon: Icons.school,
              title: 'Skill Assessment',
              subtitle: 'Take the new skill quiz',
              color: _isDark ? Color(0xFF1B2D3C) : Colors.blue.shade100,
              iconColor: Colors.blue,
              textColor: _isDark ? Colors.white : Colors.black,
            ),
            SizedBox(height: 8),
            _NotificationCard(
              icon: Icons.notifications_active,
              title: 'Profile Incomplete',
              subtitle: 'Add more details to your profile',
              color: _isDark ? Color(0xFF3C2D1B) : Colors.orange.shade100,
              iconColor: Colors.orange,
              textColor: _isDark ? Colors.white : Colors.black,
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _GaugeWidget extends StatelessWidget {
  final bool isDark;
  const _GaugeWidget({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: CustomPaint(
        painter: _GradientArcPainter(
          progress: 0.7,
          isDark: isDark,
        ),
        child: Center(
          child: Text(
            '70%',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.deepPurple,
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
