import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:prepwise/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _profileImage;
  String? _userName;
  String? _userEmail;
  String? _userPhone;
  String? _userExperience;
  String? _userExpertise;
  List<String> _userInterests = [];
  List<String> _userDomains = [];
  List<String> _userJobAreas = [];
  bool _isEditing = false;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _expertiseController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _domainController = TextEditingController();
  final TextEditingController _jobAreaController = TextEditingController();
  final TextEditingController _interestController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
    _fetchUserDetails();
    _loadInterestsLocally();
  }

  Future<void> _fetchUserDetails() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: user.email)
          .limit(1)
          .get();
      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        setState(() {
          _userName = data['name'] ?? '';
          _userEmail = data['email'] ?? user.email;
          _userPhone = data['phone'] ?? '';
          _userExperience = data['experience']?.toString() ?? '';
          _userInterests = List<String>.from(data['interests'] ?? []);
          _userDomains = List<String>.from(data['domains'] ?? []);
          _userExpertise = data['expertise'] ?? '';
          _userJobAreas = List<String>.from(data['jobAreas'] ?? []);
          _nameController.text = _userName ?? '';
          _phoneController.text = _userPhone ?? '';
          _expertiseController.text = _userExpertise ?? '';
          _experienceController.text = _userExperience ?? '';
        });
      } else {
        setState(() {
          _userName = '';
          _userEmail = user.email;
          _userPhone = '';
          _userExperience = '';
          _userInterests = [];
          _userDomains = [];
          _userExpertise = '';
          _userJobAreas = [];
          _nameController.text = '';
          _phoneController.text = '';
          _expertiseController.text = '';
          _experienceController.text = '';
        });
      }
    }
  }

  Future<void> _loadProfileImage() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/profile_image.png');
    if (await file.exists()) {
      setState(() => _profileImage = file);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final dir = await getApplicationDocumentsDirectory();
      final saved = await File(picked.path).copy('${dir.path}/profile_image.png');
      setState(() => _profileImage = saved);
    }
  }

  Future<void> _updateProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: user.email)
          .limit(1)
          .get();
      if (snapshot.docs.isNotEmpty) {
        final docId = snapshot.docs.first.id;
        await FirebaseFirestore.instance.collection('users').doc(docId).update({
          'name': _nameController.text,
          'phone': _phoneController.text,
          'expertise': _expertiseController.text,
          'experience': int.tryParse(_experienceController.text) ?? 0,
          'domains': _userDomains,
          'jobAreas': _userJobAreas,
        });
        setState(() {
          _isEditing = false;
        });
        await _fetchUserDetails();
      }
    }
  }

  Future<void> _saveInterestsLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('user_interests', _userInterests);
  }

  Future<void> _loadInterestsLocally() async {
    final prefs = await SharedPreferences.getInstance();
    final localInterests = prefs.getStringList('user_interests');
    if (localInterests != null && localInterests.isNotEmpty) {
      setState(() {
        _userInterests = localInterests;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? Colors.black : Colors.deepPurple.shade50,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit, color: Colors.deepPurple),
            tooltip: _isEditing ? 'Save' : 'Edit',
            onPressed: () async {
              if (_isEditing) {
                await _updateProfile();
              } else {
                setState(() => _isEditing = true);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: Colors.deepPurple.shade100,
                      backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                      child: _profileImage == null
                          ? Icon(Icons.person, size: 54, color: Colors.deepPurple)
                          : null,
                    ),
                  ),
                  SizedBox(width: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName ?? 'Full Name',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        _userEmail ?? 'Email',
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 32),
              Text('Profile Information', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              SizedBox(height: 16),
              _isEditing
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(labelText: 'Full Name'),
                        ),
                        SizedBox(height: 12),
                        TextField(
                          controller: _phoneController,
                          decoration: InputDecoration(labelText: 'Phone'),
                        ),
                        SizedBox(height: 12),
                        TextField(
                          controller: _expertiseController,
                          decoration: InputDecoration(labelText: 'Experience Level'),
                        ),
                        SizedBox(height: 12),
                        TextField(
                          controller: _experienceController,
                          decoration: InputDecoration(labelText: 'Experience (Years)'),
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: 24),
                        // Editable Domains
                        Text('Domains', style: TextStyle(fontSize: 16, color: Colors.grey[700], fontWeight: FontWeight.w500)),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: _userDomains.map((domain) => Chip(
                            label: Text(domain),
                            onDeleted: () {
                              setState(() {
                                _userDomains.remove(domain);
                              });
                            },
                          )).toList(),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _domainController,
                                decoration: InputDecoration(hintText: 'Add domain'),
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.add),
                              onPressed: () {
                                final value = _domainController.text.trim();
                                if (value.isNotEmpty && !_userDomains.contains(value)) {
                                  setState(() {
                                    _userDomains.add(value);
                                    _domainController.clear();
                                  });
                                }
                              },
                              color: isDark ? Colors.deepPurpleAccent.withOpacity(0.7) : null,
                              splashColor: isDark ? Colors.deepPurple.withOpacity(0.2) : null,
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        // Editable Job Areas
                        Text('Job Areas', style: TextStyle(fontSize: 16, color: Colors.grey[700], fontWeight: FontWeight.w500)),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: _userJobAreas.map((job) => Chip(
                            label: Text(job),
                            onDeleted: () {
                              setState(() {
                                _userJobAreas.remove(job);
                              });
                            },
                          )).toList(),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _jobAreaController,
                                decoration: InputDecoration(hintText: 'Add job area'),
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.add),
                              onPressed: () {
                                final value = _jobAreaController.text.trim();
                                if (value.isNotEmpty && !_userJobAreas.contains(value)) {
                                  setState(() {
                                    _userJobAreas.add(value);
                                    _jobAreaController.clear();
                                  });
                                }
                              },
                              color: isDark ? Colors.deepPurpleAccent.withOpacity(0.7) : null,
                              splashColor: isDark ? Colors.deepPurple.withOpacity(0.2) : null,
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                      ],
                    )
                  : Column(
                      children: [
                        _buildInfoField('Phone', _userPhone),
                        SizedBox(height: 12),
                        _buildInfoField('Experience Level', _userExpertise),
                        SizedBox(height: 12),
                        _buildListField('Domains', _userDomains),
                        SizedBox(height: 12),
                        _buildListField('Job Areas', _userJobAreas),
                        SizedBox(height: 12),
                        _buildInfoField('Experience (Years)', _userExperience),
                        SizedBox(height: 24),
                      ],
                    ),
              Text('Interests', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: _userInterests.isNotEmpty
                          ? _userInterests.map((interest) => Chip(
                                label: Text(interest, style: TextStyle(color: isDark ? Colors.white : Colors.deepPurple)),
                                backgroundColor: isDark ? Colors.deepPurple.withOpacity(0.3) : Colors.deepPurple.shade50,
                                onDeleted: () {
                                  setState(() {
                                    _userInterests.remove(interest);
                                  });
                                },
                              )).toList()
                          : [Text('No interests added', style: TextStyle(color: isDark ? Colors.white : Colors.grey))],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.add),
                    tooltip: 'Add Interest',
                    onPressed: () async {
                      final value = await showDialog<String>(
                        context: context,
                        builder: (context) {
                          final TextEditingController _dialogController = TextEditingController();
                          return AlertDialog(
                            title: Text('Add Interest'),
                            content: TextField(
                              controller: _dialogController,
                              decoration: InputDecoration(hintText: 'Enter interest'),
                              autofocus: true,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, _dialogController.text.trim()),
                                child: Text('Add'),
                              ),
                            ],
                          );
                        },
                      );
                      if (value != null && value.isNotEmpty && !_userInterests.contains(value)) {
                        setState(() {
                          _userInterests.add(value);
                        });
                        _saveInterestsLocally();
                      }
                    },
                    color: isDark ? Colors.deepPurpleAccent.withOpacity(0.7) : null,
                    splashColor: isDark ? Colors.deepPurple.withOpacity(0.2) : null,
                  ),
                ],
              ),
              SizedBox(height: 24),
              SizedBox(height: 32),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                    if (mounted) {
                      Navigator.pushNamedAndRemoveUntil(context, '/signup', (route) => false);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  ),
                  child: Text('Logout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                ),
              ),
              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoField(String label, String? value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 16, color: isDark ? Colors.white : Colors.grey[700])),
        SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.deepPurple.shade100, width: 1.5),
            borderRadius: BorderRadius.circular(10),
            color: Colors.deepPurple.shade50.withOpacity(0.2),
          ),
          child: Text(
            value?.isNotEmpty == true ? value! : '-',
            style: TextStyle(fontSize: 16, color: isDark ? Colors.white : Colors.black),
          ),
        ),
      ],
    );
  }

  Widget _buildListField(String label, List<String> values) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 120,
                child: Text(label, style: TextStyle(fontSize: 16, color: isDark ? Colors.white : Colors.grey[700], fontWeight: FontWeight.w500)),
              ),
              Expanded(
                child: values.isNotEmpty
                    ? Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: values.map((v) => Chip(
                          label: Text(v, style: TextStyle(color: isDark ? Colors.white : Colors.deepPurple)),
                          backgroundColor: isDark ? Colors.deepPurple.withOpacity(0.3) : Colors.deepPurple.shade50,
                          labelStyle: TextStyle(color: Colors.deepPurple),
                        )).toList(),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text('-', style: TextStyle(fontSize: 16, color: isDark ? Colors.white : Colors.black)),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
