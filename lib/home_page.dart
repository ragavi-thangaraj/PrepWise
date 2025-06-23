import 'package:flutter/material.dart';
import 'chatbot_page.dart';
import 'profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userName = user?.displayName ?? 'User';
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmall = screenWidth < 400;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfilePage()),
              );
            },
            child: CircleAvatar(
              backgroundColor: Colors.deepPurple.shade100,
              child: Icon(Icons.person, color: Colors.deepPurple, size: 28),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_none, color: Colors.deepPurple, size: 28),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $userName! 👋',
              style: TextStyle(fontSize: isSmall ? 22 : 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              'Ready to crack your next interview?',
              style: TextStyle(fontSize: isSmall ? 14 : 16, color: Colors.black54),
            ),
            SizedBox(height: 18),
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(isSmall ? 10 : 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [Colors.deepPurple.shade50, Colors.deepPurple.shade100],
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
                          Text('Next Scheduled Interview:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 14 : 16)),
                          SizedBox(height: 8),
                          Text('Company: [Company Name]', style: TextStyle(fontSize: isSmall ? 12 : 14)),
                          Text('Date: [Date]   |   Time: [Time]', style: TextStyle(fontSize: isSmall ? 12 : 14)),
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
                      child: Text('Join', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 22),
            Text('Your Interview Progress', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 18)),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(value: 0.6, minHeight: 10, backgroundColor: Colors.deepPurple.shade50, color: Colors.deepPurple),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: LinearProgressIndicator(value: 0.4, minHeight: 10, backgroundColor: Colors.orange.shade50, color: Colors.orange),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(value: 0.8, minHeight: 10, backgroundColor: Colors.green.shade50, color: Colors.green),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: LinearProgressIndicator(value: 0.5, minHeight: 10, backgroundColor: Colors.blue.shade50, color: Colors.blue),
                ),
              ],
            ),
            SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quick Access', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 17)),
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
                                  color: Colors.deepPurple.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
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
                                    Text('Chatbot', style: TextStyle(fontSize: isSmall ? 11 : 13, fontWeight: FontWeight.w500)),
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
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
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
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              height: isSmall ? 60 : 70,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Reminders / Alerts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 15 : 17)),
                      SizedBox(height: 10),
                      _NotificationCard(
                        icon: Icons.alarm,
                        title: 'Upcoming Interview',
                        subtitle: 'Tomorrow at 10:00 AM',
                        color: Colors.deepPurple.shade100,
                        iconColor: Colors.deepPurple,
                      ),
                      SizedBox(height: 8),
                      _NotificationCard(
                        icon: Icons.check_circle_outline,
                        title: 'Practice Session',
                        subtitle: 'Completed 2 days ago',
                        color: Colors.green.shade100,
                        iconColor: Colors.green,
                      ),
                      SizedBox(height: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        ),
                        onPressed: () {},
                        child: Text('Schedule New Interview', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 22),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(isSmall ? 10 : 16),
                child: Text('Daily Tip / Quote:', style: TextStyle(fontSize: isSmall ? 13 : 15)),
              ),
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color iconColor;

  const _NotificationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: iconColor, size: 28),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }
}
