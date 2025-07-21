import 'package:flutter/material.dart';
import 'theme_controller.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_page.dart';

class CodeGearPage extends StatefulWidget {
  const CodeGearPage({Key? key}) : super(key: key);

  @override
  State<CodeGearPage> createState() => _CodeGearPageState();
}

class _CodeGearPageState extends State<CodeGearPage> with SingleTickerProviderStateMixin {
  bool _showSidebar = false;
  late AnimationController _sidebarController;
  late Animation<double> _sidebarAnimation;
  int _selectedIndex = 1; // For BottomNavigationBar
  String? _leetcodeUsername;
  Map<String, dynamic>? _leetcodeData;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _sidebarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _sidebarAnimation = Tween<double>(begin: -240, end: 0).animate(
      CurvedAnimation(parent: _sidebarController, curve: Curves.easeInOut),
    );
    _loadUsernameAndFetch();
  }

  @override
  void dispose() {
    _sidebarController.dispose();
    super.dispose();
  }

  void _toggleSidebar() {
    setState(() {
      _showSidebar = !_showSidebar;
      if (_showSidebar) {
        _sidebarController.forward();
      } else {
        _sidebarController.reverse();
      }
    });
  }

  Future<void> _loadUsernameAndFetch() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUsername = prefs.getString('leetcode_username');
    if (savedUsername == null) {
      // Let the user click the button to enter a username, don't pop up automatically.
      // WidgetsBinding.instance.addPostFrameCallback((_) => _askForLeetCodeUsername());
    } else {
      setState(() {
        _leetcodeUsername = savedUsername;
      });
      _fetchLeetCodeData(savedUsername);
    }
  }

  Future<void> _handleSwitchAccount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('leetcode_username');
    setState(() {
      _leetcodeData = null;
      _leetcodeUsername = null;
    });
    // Prompt for new user
    _askForLeetCodeUsername();
  }

  Future<void> _askForLeetCodeUsername() async {
    final controller = TextEditingController(text: _leetcodeUsername ?? '');
    bool rememberMe = true; // Default to true

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: Text('LeetCode Account'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  decoration: InputDecoration(hintText: 'Enter LeetCode username'),
                  autofocus: true,
                ),
                SizedBox(height: 8),
                CheckboxListTile(
                  title: Text('Remember Me'),
                  value: rememberMe,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => rememberMe = val);
                    }
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  activeColor: Colors.deepPurple,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, controller.text.trim());
                },
                child: Text('Fetch'),
              ),
            ],
          );
        });
      },
    );

    if (result != null && result.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      if (rememberMe) {
        await prefs.setString('leetcode_username', result);
      } else {
        await prefs.remove('leetcode_username');
      }
      setState(() {
        _leetcodeUsername = result;
      });
      _fetchLeetCodeData(result);
    }
  }

  Future<void> _fetchLeetCodeData(String username) async {
    setState(() {
      _loading = true;
      _error = null;
      _leetcodeData = null;
    });
    try {
      final url = Uri.parse('https://leetcode-api-pied.vercel.app/user/$username');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          _leetcodeData = Map<String, dynamic>.from(json.decode(response.body));
        });
      } else {
        setState(() {
          _error = 'User not found or API error.';
          _leetcodeData = null;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to fetch data.';
        _leetcodeData = null;
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/logo.png', width: 120, height: 120, fit: BoxFit.cover),
        ),
        actions: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 4.0),
                child: Row(
                  children: [
                    Text('🔥', style: TextStyle(fontSize: 24)),
                    SizedBox(width: 2),
                    Text('5', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isDark ? Colors.white : Colors.deepPurple)),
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
                  // You can copy the settings modal logic from HomePage if needed
                },
              ),
            ],
          ),
        ],
      ),
      backgroundColor: isDark ? Color(0xFF181A20) : Colors.white,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: isDark ? Color(0xFF23243A) : Colors.white,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: isDark ? Colors.white54 : Colors.black54,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/');
          } else if (index == 1) {
            // Stay on CodeGearPage
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/chatbot');
          }
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Code Gear'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Chatbot'),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _leetcodeData != null
                  ? _buildLeetCodeDashboard(context)
                  : Center(
                      child: ElevatedButton(
                        onPressed: _askForLeetCodeUsername,
                        child: Text('Enter LeetCode Username'),
                      ),
                    ),
    );
  }

  Widget _buildLeetCodeDashboard(BuildContext context) {
    final data = _leetcodeData!;
    final profile = data['profile'] ?? {};
    final submitStats = data['submitStats'] ?? {};
    final acSubmissionNum = (submitStats['acSubmissionNum'] as List?) ?? [];
    final totalSubmissionNum = (submitStats['totalSubmissionNum'] as List?) ?? [];
    String getStat(String difficulty, String key) {
      final stat = acSubmissionNum.firstWhere((e) => e['difficulty'] == difficulty, orElse: () => null);
      return stat != null ? stat[key].toString() : '-';
    }
    String getTotalStat(String difficulty, String key) {
      final stat = totalSubmissionNum.firstWhere((e) => e['difficulty'] == difficulty, orElse: () => null);
      return stat != null ? stat[key].toString() : '-';
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('LeetCode Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
          SizedBox(height: 16),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.deepPurple.shade100,
                    child: Icon(Icons.person, size: 38, color: Colors.deepPurple),
                  ),
                  SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile['realName'] ?? data['username'] ?? '-', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                        SizedBox(height: 4),
                        Text('Ranking: ${profile['ranking'] ?? '-'}', style: TextStyle(color: Colors.deepPurple)),
                        SizedBox(height: 4),
                        Text('Reputation: ${profile['reputation'] ?? '-'}'),
                        if ((profile['aboutMe'] ?? '').toString().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Text(profile['aboutMe'], style: TextStyle(fontStyle: FontStyle.italic)),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.logout, color: Colors.deepPurple),
                    tooltip: 'Switch Account',
                    onPressed: _handleSwitchAccount,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 24),
          Text('Submission Stats', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _statCard('All Solved', getStat('All', 'count'), Icons.verified, Colors.greenAccent),
              _statCard('All Submissions', getTotalStat('All', 'submissions'), Icons.pie_chart, Colors.blueAccent),
              _statCard('Easy Solved', getStat('Easy', 'count'), Icons.check_circle, Colors.green),
              _statCard('Medium Solved', getStat('Medium', 'count'), Icons.check_circle, Colors.orange),
              _statCard('Hard Solved', getStat('Hard', 'count'), Icons.check_circle, Colors.red),
            ],
          ),
          SizedBox(height: 24),
          Text('Difficulty Breakdown', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          SizedBox(height: 12),
          _progressBar('Easy', int.tryParse(getStat('Easy', 'count')) ?? 0, int.tryParse(getTotalStat('Easy', 'submissions')) ?? 1, Colors.green),
          _progressBar('Medium', int.tryParse(getStat('Medium', 'count')) ?? 0, int.tryParse(getTotalStat('Medium', 'submissions')) ?? 1, Colors.orange),
          _progressBar('Hard', int.tryParse(getStat('Hard', 'count')) ?? 0, int.tryParse(getTotalStat('Hard', 'submissions')) ?? 1, Colors.red),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 150,
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [Colors.white, Colors.grey[100]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.18),
            child: Icon(icon, color: color, size: 24),
            radius: 20,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
                Text(value, style: TextStyle(color: Colors.black54, fontSize: 12), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressBar(String label, int solved, int total, Color color) {
    final percent = total > 0 ? solved / total : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 60, child: Text(label, style: TextStyle(fontSize: 12))),
          Expanded(
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: color.withOpacity(0.15),
              color: color,
              minHeight: 8,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          SizedBox(width: 8),
          Text('$solved/$total', style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final double width;
  final VoidCallback onClose;
  final bool visible;
  const _Sidebar({required this.width, required this.onClose, required this.visible});

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': Icons.dashboard, 'label': 'Overview'},
      {'icon': Icons.emoji_events, 'label': 'Badges'},
      {'icon': Icons.extension, 'label': 'Problems'},
      {'icon': Icons.emoji_events, 'label': 'Contest'},
      {'icon': Icons.calendar_today, 'label': 'Calendar'},
      {'icon': Icons.history, 'label': 'History'},
      {'icon': Icons.menu_book, 'label': 'Docs'},
    ];
    return Material(
      elevation: 16,
      color: Colors.white,
      child: Container(
        width: width,
        height: MediaQuery.of(context).size.height,
        child: Column(
          children: [
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: Icon(Icons.close, color: Colors.deepPurple),
                onPressed: onClose,
              ),
            ),
            ...items.map((item) => ListTile(
                  leading: Icon(item['icon'] as IconData, color: Colors.deepPurple),
                  title: Text(item['label'] as String, style: TextStyle(fontWeight: FontWeight.w500)),
                  selected: item['label'] == 'Overview',
                  selectedTileColor: Colors.deepPurple.withOpacity(0.08),
                  onTap: () {},
                )),
          ],
        ),
      ),
    );
  }
}
