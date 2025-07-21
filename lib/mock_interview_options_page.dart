import 'package:flutter/material.dart';
import 'package:prepwise/profile_page.dart';
import 'package:prepwise/theme_controller.dart';

class MockInterviewOptionsPage extends StatelessWidget {
  const MockInterviewOptionsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmall = screenWidth < 400;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white,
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 16),
              // Woman gif full width, no crop, fit to mobile
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/woman.gif',
                    width: screenWidth * 0.85,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(height: 24),
              // Removed the 'Take the Interview' button
              SizedBox(height: 32),
              // Two gradient icon buttons below the gif
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _GradientIconButton(
                    icon: Icons.graphic_eq, // audio bubbles
                    label: 'Audio',
                    gradient: LinearGradient(colors: [Color(0xFFB2A4FF), Color(0xFFB9F3E4)]),
                    onTap: () {
                      // TODO: Audio action
                    },
                  ),
                  SizedBox(width: 32),
                  _GradientIconButton(
                    icon: Icons.videocam_rounded, // video call
                    label: 'Video',
                    gradient: LinearGradient(colors: [Color(0xFFFFE5E0), Color(0xFFF7C8E0)]),
                    onTap: () {
                      // TODO: Video action
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionBox extends StatefulWidget {
  final String title;
  final IconData icon;
  final bool isAnimated;
  final String imagePath;
  final VoidCallback onTap;

  const _OptionBox({
    required this.title,
    required this.icon,
    required this.isAnimated,
    required this.imagePath,
    required this.onTap,
  });

  @override
  State<_OptionBox> createState() => _OptionBoxState();
}

class _OptionBoxState extends State<_OptionBox> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(seconds: 2))..repeat(reverse: true);
    _animation = Tween<double>(begin: 1.0, end: 1.2).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getBoxColor() {
    // Matte, non-uniform colors for each box
    if (widget.title.contains('audio')) {
      return const Color(0xFFE0D7F5); // matte lavender
    } else if (widget.title.contains('video')) {
      return const Color(0xFFFFE5E0); // matte peach
    }
    return Colors.deepPurple.shade50;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final boxSize = (screenWidth - 2 * 24 - 24) / 2;
    final iconWidget = (widget.title.contains('video') || widget.isAnimated)
        ? ScaleTransition(
            scale: _animation,
            child: Icon(widget.icon, color: Colors.deepPurple, size: boxSize * 0.33),
          )
        : Icon(widget.icon, color: Colors.deepPurple, size: boxSize * 0.33);
    return GestureDetector(
      onTap: widget.onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: boxSize > 100 ? boxSize : 100,
            height: boxSize > 100 ? boxSize : 100,
            decoration: BoxDecoration(
              color: _getBoxColor(),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.withOpacity(0.08),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                iconWidget,
                SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(widget.title, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600, fontSize: boxSize * 0.12, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.deepPurple)),
                ),
              ],
            ),
          ),
          Positioned(
            top: -boxSize * 0.15,
            right: -boxSize * 0.15,
            child: Container(
              width: boxSize * 0.28,
              height: boxSize * 0.28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(widget.imagePath, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Icon(Icons.image, color: Colors.grey)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;

  const _GradientIconButton({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: screenWidth * 0.22,
        height: screenWidth * 0.22,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: screenWidth * 0.10),
            SizedBox(height: 10),
            Text(label, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}
