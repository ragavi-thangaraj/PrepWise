import 'package:flutter/material.dart';
import 'package:prepwise/controllers/signup_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignupPage extends StatefulWidget {
  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  // Change from final to late final
  late final SignupController _signUpController;

  final _formKey = GlobalKey<FormState>();

  // Form fields
  String? name, email, phone, password, confirmPassword, experience;
  List<String> selectedDomains = [];
  List<String> selectedJobAreas = [];
  String? expertise;

  // Add these to your state variables
  final TextEditingController _otherDomainController = TextEditingController();
  final TextEditingController _otherJobAreaController = TextEditingController();
  bool showOtherDomainInput = false;
  bool showOtherJobAreaInput = false;

  final List<Map<String, dynamic>> domainOptions = [
    {'label': 'Full Stack', 'icon': Icons.layers},
    {'label': 'Backend', 'icon': Icons.storage},
    {'label': 'Frontend', 'icon': Icons.web},
    {'label': 'Database', 'icon': Icons.storage_rounded},
    {'label': 'Cloud', 'icon': Icons.cloud},
    {'label': 'DevOps', 'icon': Icons.settings_applications},
    {'label': 'AI/ML', 'icon': Icons.computer},
    {'label': 'Cybersecurity', 'icon': Icons.security},
    {'label': 'Data Science', 'icon': Icons.bar_chart},
    {'label': 'Blockchain', 'icon': Icons.block},
    {'label': 'UI/UX Design', 'icon': Icons.design_services},
    {'label': 'Others', 'icon': Icons.add},
  ];

  final List<Map<String, dynamic>> jobAreaOptions = [
    {'label': 'Web Development', 'icon': Icons.web},
    {'label': 'Mobile Development', 'icon': Icons.phone_android},
    {'label': 'Cloud Computing', 'icon': Icons.cloud},
    {'label': 'Data Science', 'icon': Icons.bar_chart},
    {'label': 'AI/ML', 'icon': Icons.computer},
    {'label': 'Cybersecurity', 'icon': Icons.security},
    {'label': 'DevOps', 'icon': Icons.settings_applications},
    {'label': 'Blockchain', 'icon': Icons.block},
    {'label': 'UI/UX Design', 'icon': Icons.design_services},
    {'label': 'Game Development', 'icon': Icons.videogame_asset},
    {'label': 'Software Engineering', 'icon': Icons.code},
    {'label': 'Data Engineering', 'icon': Icons.storage_rounded},
    {'label': 'Others', 'icon': Icons.add},
  ];

  final List<Map<String, dynamic>> expertiseOptions = [
    {'label': 'Beginner', 'icon': Icons.emoji_emotions},
    {'label': 'Intermediate', 'icon': Icons.emoji_people},
    {'label': 'Expert', 'icon': Icons.emoji_events},
  ];

  // Add controllers for all text fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _signUpController = SignupController();

    // Initialize controllers with existing values if any
    _nameController.text = name ?? '';
    _emailController.text = email ?? '';
    _phoneController.text = phone ?? '';
    _passwordController.text = password ?? '';
    _confirmPasswordController.text = confirmPassword ?? '';
    _experienceController.text = experience ?? '';
  }

  @override
  void dispose() {
    _otherDomainController.dispose();
    _otherJobAreaController.dispose();
    _signUpController.dispose();

    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  // Add validation error messages
  String? nameError;
  String? emailError;
  String? phoneError;
  String? passwordError;
  String? domainError;
  String? expertiseError;
  String? jobAreaError;
  String? experienceError;

  // Add validation methods
  bool _validateEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  bool _validatePhone(String phone) {
    final phoneRegex = RegExp(r'^\d{10}$');
    return phoneRegex.hasMatch(phone);
  }

  void _validatePersonalDetails() {
    setState(() {
      // Name validation
      if (name?.isEmpty ?? true) {
        nameError = 'Name is required';
      } else if (name!.length < 3) {
        nameError = 'Name must be at least 3 characters';
      } else {
        nameError = null;
      }

      // Email validation
      if (email?.isEmpty ?? true) {
        emailError = 'Email is required';
      } else if (!_validateEmail(email!)) {
        emailError = 'Please enter a valid email';
      } else {
        emailError = null;
      }

      // Phone validation
      if (phone?.isEmpty ?? true) {
        phoneError = 'Phone number is required';
      } else if (!_validatePhone(phone!)) {
        phoneError = 'Please enter a valid 10-digit number';
      } else {
        phoneError = null;
      }
    });
  }


  bool _validatePasswords() {
    if (password?.isEmpty ?? true) {
      setState(() => passwordError = 'Password is required');
      return false;
    }
    if (password!.length < 8) {
      setState(() => passwordError = 'Password must be at least 8 characters');
      return false;
    }
    if (!password!.contains(RegExp(r'[A-Z]'))) {
      setState(() => passwordError = 'Password must contain at least one uppercase letter');
      return false;
    }
    if (!password!.contains(RegExp(r'[a-z]'))) {
      setState(() => passwordError = 'Password must contain at least one lowercase letter');
      return false;
    }
    if (!password!.contains(RegExp(r'[0-9]'))) {
      setState(() => passwordError = 'Password must contain at least one number');
      return false;
    }
    if (!password!.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      setState(() => passwordError = 'Password must contain at least one special character');
      return false;
    }
    if (confirmPassword?.isEmpty ?? true) {
      setState(() => passwordError = 'Please confirm your password');
      return false;
    }
    if (password != confirmPassword) {
      setState(() => passwordError = 'Passwords do not match');
      return false;
    }

    setState(() => passwordError = null);
    return true;
  }

  void _validateDomainAndExpertise() {
    setState(() {
      if (selectedDomains.isEmpty) {
        domainError = 'Please select at least one domain';
      } else {
        domainError = null;
      }

      if (expertise == null) {
        expertiseError = 'Please select your expertise level';
      } else {
        expertiseError = null;
      }
    });
  }

  void _validateJobAreaAndExperience() {
    setState(() {
      if (selectedJobAreas.isEmpty) {
        jobAreaError = 'Please select at least one job area';
      } else {
        jobAreaError = null;
      }

      if (experience?.isEmpty ?? true) {
        experienceError = 'Experience is required';
      } else if (!RegExp(r'^\d+$').hasMatch(experience!)) {
        experienceError = 'Please enter a valid number';
      } else if (int.parse(experience!) > 50) {
        experienceError = 'Please enter a valid experience';
      } else {
        experienceError = null;
      }
    });
  }

  Widget _personalDetailsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Personal Details',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
          ),
        ),
        SizedBox(height: 24),
        // Form fields
        TextFormField(
          controller: _nameController,
          style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
          decoration: _inputDecoration('Full Name', Icons.person).copyWith(
            errorText: nameError,
          ),
          onChanged: (v) {
            setState(() {
              name = v;
              _validatePersonalDetails();
            });
          },
        ),
        SizedBox(height: 16),
        TextFormField(
          controller: _emailController,
          style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
          decoration: _inputDecoration('Email', Icons.email).copyWith(
            errorText: emailError,
          ),
          onChanged: (v) {
            setState(() {
              email = v;
              _validatePersonalDetails();
            });
          },
        ),
        SizedBox(height: 16),
        TextFormField(
          controller: _phoneController,
          style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
          decoration: _inputDecoration('Phone', Icons.phone).copyWith(
            errorText: phoneError,
          ),
          onChanged: (v) {
            setState(() {
              phone = v;
              _validatePersonalDetails();
            });
          },
        ),
        _loginText(),
        Spacer(),
        // Next button at bottom right
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0, right: 16.0),
          child: Align(
            alignment: Alignment.bottomRight,
            child: _nextButton(
              enabled: name?.isNotEmpty == true && 
                      email?.isNotEmpty == true && 
                      phone?.isNotEmpty == true && 
                      nameError == null && 
                      emailError == null && 
                      phoneError == null
            ),
          ),
        ),
      ],
    );
  }

  // Add these to your state variables
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  // Update password fields in _passwordPage()
  Widget _passwordPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set Password',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
          ),
        ),
        SizedBox(height: 24),
        TextFormField(
          controller: _passwordController,
          style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
          decoration: InputDecoration(
            labelText: 'Password',
            labelStyle: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[400] : Colors.grey[600]),
            prefixIcon: Icon(Icons.lock, color: Color(0xFF6D5BFF)),
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                color: Color(0xFF6D5BFF),
              ),
              onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.dark ? Color(0xFF23243A) : Colors.white,
          ),
          obscureText: !_isPasswordVisible,
          onChanged: (v) => setState(() {
            password = v;
            _validatePasswords();
          }),
        ),
        SizedBox(height: 16),
        TextFormField(
          controller: _confirmPasswordController,
          style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
          decoration: InputDecoration(
            labelText: 'Confirm Password',
            labelStyle: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[400] : Colors.grey[600]),
            prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF6D5BFF)),
            suffixIcon: IconButton(
              icon: Icon(
                _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                color: Color(0xFF6D5BFF),
              ),
              onPressed: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.dark ? Color(0xFF23243A) : Colors.white,
          ),
          obscureText: !_isConfirmPasswordVisible,
          onChanged: (v) => setState(() {
            confirmPassword = v;
            _validatePasswords();
          }),
        ),
        if (passwordError != null)
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              passwordError!,
              style: TextStyle(color: Colors.red),
            ),
          ),
        Spacer(),
        SizedBox(
          width: double.infinity,
          child: Row(
            children: [
              Expanded(child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: _previousButton(),
              )),
              Expanded(child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: _nextButton(enabled: password != null && 
                           confirmPassword != null && 
                           passwordError == null &&
                           _validatePasswords()),
              )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _domainExpertisePage() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Domain & Expertise',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
            ),
          ),
          SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ...domainOptions.map((domain) {
                bool isSelected = selectedDomains.contains(domain['label']);
                return FilterChip(
                  label: Text(
                    domain['label'],
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? Colors.white 
                          : (isSelected ? Colors.white : Color(0xFF6D5BFF)),
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (domain['label'] == 'Others') {
                        showOtherDomainInput = selected;
                        if (!selected) {
                          selectedDomains.removeWhere((item) => !domainOptions.any((d) => d['label'] == item));
                        }
                      } else {
                        if (selected) {
                          selectedDomains.add(domain['label']);
                        } else {
                          selectedDomains.remove(domain['label']);
                        }
                      }
                    });
                  },
                  backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.transparent,
                  selectedColor: Color(0xFF6D5BFF),
                  showCheckmark: true,
                  checkmarkColor: Colors.white,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF6D5BFF) : Colors.grey[300]!,
                      width: 1.5,
                    ),
                  ),
                );
              }).toList(),
              if (showOtherDomainInput)
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(top: 8),
                  child: TextFormField(
                    controller: _otherDomainController,
                    style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Enter other domain',
                      hintStyle: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[400] : Colors.grey[600]),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withOpacity(0.5) : Colors.grey[300]!,
                        ),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white,
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty) {
                        setState(() {
                          selectedDomains.add(value);
                        });
                      }
                    },
                  ),
                ),
            ],
          ),
          SizedBox(height: 24),
          Text(
            'Level of Expertise',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
            ),
          ),
          SizedBox(height: 12),
          Wrap(
            spacing: 12,
            children: expertiseOptions.map((level) {
              bool isSelected = expertise == level['label'];
              return ChoiceChip(
                label: Text(
                  level['label'],
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : (Theme.of(context).brightness == Brightness.dark ? Colors.white : Color(0xFF6D5BFF)),
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => expertise = selected ? level['label'] : null);
                },
                backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.transparent,
                selectedColor: Color(0xFF6D5BFF),
                shape: StadiumBorder(
                  side: BorderSide(
                    color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF6D5BFF) : Colors.grey[300]!,
                  ),
                ),
              );
            }).toList(),
          ),
          if (domainError != null)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                domainError!,
                style: TextStyle(color: Colors.red),
              ),
            ),
          if (expertiseError != null)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                expertiseError!,
                style: TextStyle(color: Colors.red),
              ),
            ),
          Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: _previousButton(),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: selectedDomains.isNotEmpty && expertise != null
                        ? () {
                            // Validate and navigate
                            _validateDomainAndExpertise();
                            if (domainError == null && expertiseError == null) {
                              _signUpController.nextPage();
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).brightness == Brightness.dark ? Color(0xFF6D5BFF) : Color(0xFF6D5BFF),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      minimumSize: Size(150, 48),
                      disabledBackgroundColor: Colors.grey,
                    ),
                    child: Text(
                      'Next',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _finalPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Job Area & Experience',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Select Job Areas',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
            ),
          ),
          SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: jobAreaOptions.map((job) {
              bool isSelected = selectedJobAreas.contains(job['label']);
              return FilterChip(
                label: Text(
                  job['label'],
                  style: TextStyle(
                    color: isSelected 
                        ? Colors.white 
                        : (Theme.of(context).brightness == Brightness.dark ? Color(0xFF6D5BFF) : Color(0xFF6D5BFF)),
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (job['label'] == 'Others') {
                      showOtherJobAreaInput = selected;
                      if (!selected) {
                        selectedJobAreas.remove(_otherJobAreaController.text);
                        _otherJobAreaController.clear();
                      }
                    } else {
                      if (selected) {
                        selectedJobAreas.add(job['label']);
                      } else {
                        selectedJobAreas.remove(job['label']);
                      }
                    }
                  });
                },
                backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.transparent,
                selectedColor: Color(0xFF6D5BFF),
                showCheckmark: true,
                checkmarkColor: Colors.white,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withOpacity(0.5) : Colors.grey[300]!,
                  ),
                ),
              );
            }).toList(),
          ),
          if (showOtherJobAreaInput)
            Container(
              width: 200,
              child: TextFormField(
                controller: _otherJobAreaController,
                style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
                decoration: InputDecoration(
                  hintText: 'Enter job area',
                  hintStyle: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[400] : Colors.grey[600]),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark ? Color(0xFF23243A) : Colors.white,
                ),
                onChanged: (value) {
                  setState(() {
                    if (value.isNotEmpty) {
                      selectedJobAreas.add(value);
                    }
                  });
                },
              ),
            ),
          SizedBox(height: 24),
          Text(
            'Experience',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
            ),
          ),
          SizedBox(height: 12),
          TextFormField(
            controller: _experienceController,
            style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
            decoration: _inputDecoration('Years of Experience', Icons.work).copyWith(
              errorText: experienceError,
            ),
            onChanged: (v) {
              setState(() {
                experience = v;
                _validateJobAreaAndExperience();
              });
            },
            keyboardType: TextInputType.number,
          ),
          if (jobAreaError != null)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                jobAreaError!,
                style: TextStyle(color: Colors.red),
              ),
            ),
          Spacer(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _previousButton(),
                _submitButton(
                  enabled: jobAreaError == null && 
                          experienceError == null &&
                          selectedJobAreas.isNotEmpty && 
                          experience?.isNotEmpty == true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? Color(0xFF181A20) : Colors.white,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
            // Header with theme toggle
            Padding(
              padding: const EdgeInsets.only(top: 16.0, right: 16.0),
              child: Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: Icon(
                    Theme.of(context).brightness == Brightness.dark ? Icons.light_mode : Icons.dark_mode,
                    color: Color(0xFF6D5BFF),
                  ),
                  onPressed: () => setState(() {
                    // Toggle theme
                    final brightness = Theme.of(context).brightness;
                    final newBrightness = brightness == Brightness.dark ? Brightness.light : Brightness.dark;
                    // Apply new theme
                    Theme.of(context).copyWith(brightness: newBrightness);
                  }),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 24.0),
              child: Center(
                child: Text(
                  'Sign Up',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w300,
                    color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
                  ),
                ),
              ),
            ),
            
            // PageView wrapped in Expanded
            Expanded(
              child: PageView(
                controller: _signUpController.pageController,
                physics: NeverScrollableScrollPhysics(),
                children: [
                  _buildScrollablePage(_personalDetailsPage()),
                  _buildScrollablePage(_passwordPage()),
                  _buildScrollablePage(_domainExpertisePage()),
                  _buildScrollablePage(_finalPage()),
                ],
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[400] : Colors.grey[600]),
      prefixIcon: Icon(icon, color: Color(0xFF6D5BFF)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      filled: true,
      fillColor: Theme.of(context).brightness == Brightness.dark ? Color(0xFF23243A) : Colors.white,
    );
  }

  Widget _nextButton({bool enabled = false, VoidCallback? onPressed}) {
    return ElevatedButton(
      onPressed: enabled ? (onPressed ?? _signUpController.nextPage) : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: enabled
            ? (Theme.of(context).brightness == Brightness.dark ? Color(0xFF6D5BFF) : Color(0xFF6D5BFF))
            : Colors.grey,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        minimumSize: Size(150, 48),
      ),
      child: Text('Next'),
    );
  }

  Widget _previousButton() {
    return OutlinedButton(
      onPressed: _signUpController.previousPage,
      style: OutlinedButton.styleFrom(
        foregroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.white : Color(0xFF6D5BFF),
        padding: EdgeInsets.symmetric(vertical: 16),
        side: BorderSide(
          color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Color(0xFF6D5BFF),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        minimumSize: Size(150, 48),
      ),
      child: Text('Previous'),
    );
  }

  Widget _submitButton({bool enabled = false}) {
    return ElevatedButton(
      onPressed: enabled
          ? () async {
              if (_formKey.currentState?.validate() ?? false) {
                _formKey.currentState?.save();
                // Store all user info in Firestore
                if (email != null && name != null && phone != null && password != null &&
                    selectedDomains.isNotEmpty && expertise != null &&
                    selectedJobAreas.isNotEmpty && experience != null) {
                  try {
                    await FirebaseFirestore.instance.collection('users').add({
                      'name': name,
                      'email': email,
                      'phone': phone,
                      'password': password, // Consider hashing in production
                      'domains': selectedDomains,
                      'expertise': expertise,
                      'jobAreas': selectedJobAreas,
                      'experience': int.tryParse(experience!) ?? 0,
                    });
                  } catch (e) {
                    // Handle error (e.g., show a snackbar)
                  }
                }
                // Register user with Firebase Auth
                if (email != null && password != null) {
                  try {
                    await FirebaseAuth.instance.createUserWithEmailAndPassword(
                      email: email!,
                      password: password!,
                    );
                  } catch (e) {
                    // Handle error (e.g., show a snackbar)
                  }
                }
                await Navigator.pushReplacementNamed(context, '/home');
              }
            }
          : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: enabled 
            ? (Theme.of(context).brightness == Brightness.dark ? Color(0xFF6D5BFF) : Color(0xFF6D5BFF))
            : Colors.grey,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        minimumSize: Size(150, 48),
      ),
      child: Text('Submit'),
    );
  }

  Widget _loginText() {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),

      child: Center(
        child: GestureDetector(
          onTap: () {
            Navigator.pushReplacementNamed(context, '/login');
          },
          child: Text(
            'If you already have account login.',
            style: TextStyle(
              color: Color(0xFF6D5BFF),
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ),
    );
  }

  // Helper method to create scrollable pages with proper sizing
  Widget _buildScrollablePage(Widget content) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: content,
              ),
            ),
          ),
        );
      },
    );
  }
}
