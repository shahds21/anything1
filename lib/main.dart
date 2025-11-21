import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Complete Form Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const CompleteFormScreen(),
    );
  }
}

class CompleteFormScreen extends StatefulWidget {
  const CompleteFormScreen({super.key});

  @override
  State<CompleteFormScreen> createState() => _CompleteFormScreenState();
}

class _CompleteFormScreenState extends State<CompleteFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers للحقل النصي
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();

  // حقول اختيار
  String? _gender;
  String? _country;
  DateTime? _birthDate;

  // صفحة التقييمات
  double _satisfaction = 3.0; // قيمة سلايدر 1-5
  double _progress = 50; // 0-100
  RangeValues _budgetRange = const RangeValues(20, 80);
  bool _subscribe = false;
  bool _agree = false;

  void _pickBirthDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (date != null) {
      setState(() {
        _birthDate = date;
      });
    }
  }

  void _submitForm() {
    // نتحقق من صحة الفورم
    if (!_formKey.currentState!.validate()) {
      // يوجد خطأ
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fix errors in the form')),
      );
      return;
    }
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must agree to the Terms and Conditions')),
      );
      return;
    }

    // بناء البيانات لعرضها
    final data = {
      'name': _nameCtrl.text,
      'email': _emailCtrl.text,
      'phone': _phoneCtrl.text,
      'age': _ageCtrl.text,
      'gender': _gender ?? '',
      'country': _country ?? '',
      'birthDate': _birthDate == null ? '' : DateFormat('yyyy-MM-dd').format(_birthDate!),
      'satisfaction': _satisfaction.toStringAsFixed(1),
      'progress': '${_progress.round()}%',
      'budget': '\$${_budgetRange.start.round()} - \$${_budgetRange.end.round()}',
      'subscribe': _subscribe ? 'Yes' : 'No',
    };

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Form Data'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: data.entries
                .map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text('${e.key}: ${e.value}'),
            ))
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameCtrl.clear();
    _emailCtrl.clear();
    _passwordCtrl.clear();
    _phoneCtrl.clear();
    _ageCtrl.clear();
    setState(() {
      _gender = null;
      _country = null;
      _birthDate = null;
      _satisfaction = 3.0;
      _progress = 50;
      _budgetRange = const RangeValues(20, 80);
      _subscribe = false;
      _agree = false;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Form Example'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetForm,
            tooltip: 'Reset Form',
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Personal Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.blue)),
                const SizedBox(height: 8),

                // Full Name
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.person),
                    labelText: 'Full Name *',
                    hintText: 'Please enter your name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Please enter your name';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Email
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.email),
                    labelText: 'Email Address *',
                    hintText: 'Please enter your email',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Please enter your email';
                    final emailRegex = RegExp(r"^[\w-.]+@([\w-]+\.)+[\w-]{2,4}\$");
                    if (!emailRegex.hasMatch(v.trim())) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Password
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.lock),
                    labelText: 'Password *',
                    hintText: 'Please enter a password',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Please enter a password';
                    if (v.length < 6) return 'Password must be at least 6 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Phone
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.phone),
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                // Age
                TextFormField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.cake),
                    labelText: 'Age',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),

                const Text('Demographics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),

                // Gender Dropdown
                DropdownButtonFormField<String>(
                  value: _gender,
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('Male')),
                    DropdownMenuItem(value: 'female', child: Text('Female')),
                    DropdownMenuItem(value: 'other', child: Text('Other')),
                  ],
                  decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Select your gender'),
                  onChanged: (v) => setState(() => _gender = v),
                ),
                const SizedBox(height: 12),

                // Country Dropdown
                DropdownButtonFormField<String>(
                  value: _country,
                  items: const [
                    DropdownMenuItem(value: 'us', child: Text('United States')),
                    DropdownMenuItem(value: 'uk', child: Text('United Kingdom')),
                    DropdownMenuItem(value: 'eg', child: Text('Egypt')),
                    DropdownMenuItem(value: 'sa', child: Text('Saudi Arabia')),
                    DropdownMenuItem(value: 'other', child: Text('Other')),
                  ],
                  decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Select your country'),
                  onChanged: (v) => setState(() => _country = v),
                ),
                const SizedBox(height: 18),

                const Text('Date & Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickBirthDate,
                        icon: const Icon(Icons.calendar_month),
                        label: Text(_birthDate == null ? 'Birth Date' : DateFormat('yyyy-MM-dd').format(_birthDate!)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          // مثال لعنصر وقت مفضل (هنا نستخدم حوار بسيط لاختيار وقت)
                          final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
                          if (time != null) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Preferred time: ${time.format(context)}')));
                          }
                        },
                        icon: const Icon(Icons.access_time),
                        label: const Text('Preferred Time'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // زر الذهاب إلى صفحة التقييمات
                Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RatingsPreferencesScreen(
                        satisfaction: _satisfaction,
                        progress: _progress,
                        budgetRange: _budgetRange,
                        subscribe: _subscribe,
                        agree: _agree,
                        onChanged: (s, p, br, sub, ag) {
                          setState(() {
                            _satisfaction = s;
                            _progress = p;
                            _budgetRange = br;
                            _subscribe = sub;
                            _agree = ag;
                          });
                        },
                      )),
                    ),
                    child: const Text('Go to Ratings & Preferences'),
                  ),
                ),

                const SizedBox(height: 24),

                // Check agree and submit/reset
                CheckboxListTile(
                  value: _agree,
                  onChanged: (v) => setState(() => _agree = v ?? false),
                  title: const Text('I agree to the Terms and Conditions'),
                  subtitle: const Text('You must agree to proceed'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),

                SwitchListTile(
                  value: _subscribe,
                  onChanged: (v) => setState(() => _subscribe = v),
                  title: const Text('Subscribe to Newsletter'),
                  subtitle: const Text('Receive updates and promotions'),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        child: const Text('Submit Form'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                Center(child: TextButton(onPressed: _resetForm, child: const Text('Reset Form'))),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// شاشة التقييمات والتفضيلات
class RatingsPreferencesScreen extends StatefulWidget {
  final double satisfaction;
  final double progress;
  final RangeValues budgetRange;
  final bool subscribe;
  final bool agree;
  final void Function(double satisfaction, double progress, RangeValues budgetRange, bool subscribe, bool agree) onChanged;

  const RatingsPreferencesScreen({super.key, required this.satisfaction, required this.progress, required this.budgetRange, required this.subscribe, required this.agree, required this.onChanged});

  @override
  State<RatingsPreferencesScreen> createState() => _RatingsPreferencesScreenState();
}

class _RatingsPreferencesScreenState extends State<RatingsPreferencesScreen> {
  late double _satisfaction;
  late double _progress;
  late RangeValues _budgetRange;
  late bool _subscribe;
  late bool _agree;

  @override
  void initState() {
    super.initState();
    _satisfaction = widget.satisfaction;
    _progress = widget.progress;
    _budgetRange = widget.budgetRange;
    _subscribe = widget.subscribe;
    _agree = widget.agree;
  }

  void _applyBack() {
    widget.onChanged(_satisfaction, _progress, _budgetRange, _subscribe, _agree);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ratings & Preferences')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ratings & Preferences', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.blue)),
            const SizedBox(height: 12),

            Text('Satisfaction Rating: ${_satisfaction.toStringAsFixed(1)}'),
            Slider(
              value: _satisfaction,
              min: 1,
              max: 5,
              divisions: 4,
              label: _satisfaction.toStringAsFixed(1),
              onChanged: (v) => setState(() => _satisfaction = v),
            ),

            const SizedBox(height: 8),
            Text('Progress Level: ${_progress.round()}%'),
            Slider(
              value: _progress,
              min: 0,
              max: 100,
              divisions: 100,
              label: '${_progress.round()}%',
              onChanged: (v) => setState(() => _progress = v),
            ),

            const SizedBox(height: 8),
            Text('Budget Range: \$${_budgetRange.start.round()} - \$${_budgetRange.end.round()}'),
            RangeSlider(
              values: _budgetRange,
              min: 0,
              max: 200,
              divisions: 40,
              labels: RangeLabels('\$${_budgetRange.start.round()}', '\$${_budgetRange.end.round()}'),
              onChanged: (v) => setState(() => _budgetRange = v),
            ),

            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Subscribe to Newsletter'),
              subtitle: const Text('Receive updates and promotions'),
              value: _subscribe,
              onChanged: (v) => setState(() => _subscribe = v),
            ),

            CheckboxListTile(
              title: const Text('I agree to the Terms and Conditions'),
              subtitle: const Text('You must agree to proceed'),
              value: _agree,
              onChanged: (v) => setState(() => _agree = v ?? false),
            ),

            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyBack,
                    child: const Text('Apply & Back'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
