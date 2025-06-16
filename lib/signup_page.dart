import 'package:flutter/material.dart';

class SignupPage extends StatefulWidget {
  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  String? name, email, phone, password, confirmPassword, experience;
  List<String> selectedDomains = [];
  List<String> selectedJobAreas = [];
  String? expertise;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isDark = false;
  bool _passwordsMatch = false;

  final List<Map<String, dynamic>> domainOptions = [
    {'label': 'Full Stack', 'icon': Icons.layers},
    {'label': 'Backend', 'icon': Icons.storage},
    {'label': 'Frontend', 'icon': Icons.web},
    {'label': 'Database', 'icon': Icons.storage_rounded},
    {'label': 'DevOps', 'icon': Icons.cloud_sync},
    {'label': 'System Testing', 'icon': Icons.bug_report},
    {'label': 'Cloud', 'icon': Icons.cloud},
    {'label': 'Mobile Application Development', 'icon': Icons.phone_android},
    {'label': 'SEO', 'icon': Icons.search},
    {'label': 'Others', 'icon': Icons.more_horiz},
  ];

  final List<Map<String, dynamic>> jobAreaOptions = [
    {'label': 'Full Stack', 'icon': Icons.layers},
    {'label': 'Backend', 'icon': Icons.storage},
    {'label': 'Frontend', 'icon': Icons.web},
    {'label': 'Database', 'icon': Icons.storage_rounded},
    {'label': 'DevOps', 'icon': Icons.cloud_sync},
    {'label': 'System Testing', 'icon': Icons.bug_report},
    {'label': 'Cloud', 'icon': Icons.cloud},
    {'label': 'Mobile Application Development', 'icon': Icons.phone_android},
    {'label': 'SEO', 'icon': Icons.search},
    {'label': 'Others', 'icon': Icons.more_horiz},
  ];

  final List<Map<String, dynamic>> expertiseOptions = [
    {'label': 'Beginner', 'icon': Icons.emoji_emotions},
    {'label': 'Intermediate', 'icon': Icons.emoji_people},
    {'label': 'Expert', 'icon': Icons.emoji_events},
  ];

  ThemeData get _lightTheme => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        textTheme: TextTheme(
          headlineMedium: TextStyle(
              fontFamily: 'Roboto', fontWeight: FontWeight.w300, color: Colors.black, letterSpacing: 1.2),
        ),
      );
  ThemeData get _darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Color(0xFF181A20),
        textTheme: TextTheme(
          headlineMedium: TextStyle(
              fontFamily: 'Roboto', fontWeight: FontWeight.w300, color: Colors.white, letterSpacing: 1.2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: _isDark ? _darkTheme : _lightTheme,
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(_isDark ? Icons.light_mode : Icons.dark_mode, color: Color(0xFF6D5BFF)),
              onPressed: () => setState(() => _isDark = !_isDark),
              tooltip: 'Toggle Theme',
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Sign Up', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 32)),
                  SizedBox(height: 24),
                  _minimalField('Name', (val) => name = val, TextInputType.text, Icons.person),
                  _minimalField('Email', (val) => email = val, TextInputType.emailAddress, Icons.email),
                  _minimalField('Phone Number', (val) => phone = val, TextInputType.phone, Icons.phone),
                  _passwordFields(),
                  _avatarCheckboxField('Domain', domainOptions, selectedDomains, true),
                  _avatarRadioField('Level of Expertise', expertiseOptions, (val) => setState(() => expertise = val), expertise),
                  _avatarCheckboxField('Job Area', jobAreaOptions, selectedJobAreas, false),
                  _minimalField('Experience', (val) => experience = val, TextInputType.text, Icons.timeline),
                  SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        backgroundColor: Color(0xFF6D5BFF),
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate() && selectedDomains.isNotEmpty && selectedJobAreas.isNotEmpty && expertise != null) {
                          _formKey.currentState!.save();
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Signup Successful!')));
                        } else {
                          if (selectedDomains.isEmpty || selectedJobAreas.isEmpty || expertise == null) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please select all required options.')));
                          }
                        }
                      },
                      child: Text('Sign Up', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w300)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _minimalField(String label, Function(String?) onSaved, TextInputType type, IconData icon) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _isDark ? Color(0xFF23243A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0x886D5BFF).withOpacity(0.4), // Violet-blue shadow
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Color(0xFF6D5BFF), size: 20),
              SizedBox(width: 8),
              Text(label, style: TextStyle(fontWeight: FontWeight.w300, fontSize: 16)),
            ],
          ),
          TextFormField(
            style: TextStyle(fontWeight: FontWeight.w300),
            keyboardType: type,
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.only(top: 8),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please enter $label';
              if (label == 'Email' && !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) return 'Enter a valid email';
              return null;
            },
            onSaved: onSaved,
          ),
        ],
      ),
    );
  }

  Widget _passwordFields() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _isDark ? Color(0xFF23243A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0x886D5BFF).withOpacity(0.4), // Violet-blue shadow
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock, color: Color(0xFF6D5BFF), size: 20),
              SizedBox(width: 8),
              Text('Password', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 16)),
            ],
          ),
          TextFormField(
            obscureText: _obscurePassword,
            style: TextStyle(fontWeight: FontWeight.w300),
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.only(top: 8),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off, color: Color(0xFF6D5BFF)),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please enter Password';
              password = value;
              return null;
            },
            onChanged: (val) {
              password = val;
              setState(() {
                _passwordsMatch = (confirmPassword != null && confirmPassword == password);
              });
            },
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.lock_outline, color: Color(0xFF6D5BFF), size: 20),
              SizedBox(width: 8),
              Text('Confirm Password', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 16)),
              SizedBox(width: 8),
              if (_passwordsMatch && confirmPassword != null && confirmPassword!.isNotEmpty)
                Icon(Icons.check_circle, color: Colors.green, size: 20),
            ],
          ),
          TextFormField(
            obscureText: _obscureConfirmPassword,
            style: TextStyle(fontWeight: FontWeight.w300),
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.only(top: 8),
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off, color: Color(0xFF6D5BFF)),
                onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please confirm password';
              if (value != password) return 'Passwords do not match';
              return null;
            },
            onChanged: (val) {
              confirmPassword = val;
              setState(() {
                _passwordsMatch = (password != null && password == confirmPassword);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _avatarCheckboxField(String label, List<Map<String, dynamic>> options, List<String> selected, bool isDomain) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _isDark ? Color(0xFF23243A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0x886D5BFF).withOpacity(0.4), // Violet-blue shadow
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isDomain ? Icons.domain : Icons.work, color: Color(0xFF6D5BFF), size: 20),
              SizedBox(width: 8),
              Text(label, style: TextStyle(fontWeight: FontWeight.w300, fontSize: 16)),
            ],
          ),
          Wrap(
            spacing: 8,
            children: options.map((opt) {
              return FilterChip(
                avatar: CircleAvatar(
                  backgroundColor: Color(0xFF6D5BFF).withOpacity(0.2),
                  child: Icon(opt['icon'], color: Color(0xFF6D5BFF), size: 18),
                ),
                label: Text(opt['label'], style: TextStyle(fontWeight: FontWeight.w300)),
                selected: selected.contains(opt['label']),
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      selected.add(opt['label']);
                    } else {
                      selected.remove(opt['label']);
                    }
                  });
                },
                selectedColor: Color(0xFF6D5BFF).withOpacity(0.15),
                checkmarkColor: Color(0xFF2196F3),
              );
            }).toList(),
          ),
          if (selected.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text('Select at least one option', style: TextStyle(color: Colors.red, fontSize: 12)),
            ),
        ],
      ),
    );
  }

  Widget _avatarRadioField(String label, List<Map<String, dynamic>> options, Function(String) onChanged, String? groupValue) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _isDark ? Color(0xFF23243A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0x886D5BFF).withOpacity(0.4), // Violet-blue shadow
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star, color: Color(0xFF6D5BFF), size: 20),
              SizedBox(width: 8),
              Text(label, style: TextStyle(fontWeight: FontWeight.w300, fontSize: 16)),
            ],
          ),
          Wrap(
            spacing: 8,
            children: options.map((opt) {
              return ChoiceChip(
                avatar: CircleAvatar(
                  backgroundColor: Color(0xFF6D5BFF).withOpacity(0.2),
                  child: Icon(opt['icon'], color: Color(0xFF6D5BFF), size: 18),
                ),
                label: Text(opt['label'], style: TextStyle(fontWeight: FontWeight.w300)),
                selected: groupValue == opt['label'],
                onSelected: (val) {
                  if (val) onChanged(opt['label']);
                },
                selectedColor: Color(0xFF6D5BFF).withOpacity(0.15),
              );
            }).toList(),
          ),
          if (groupValue == null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text('Select one option', style: TextStyle(color: Colors.red, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}
