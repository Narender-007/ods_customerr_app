// ============================================================
// KSN CONSULTING SERVICE — SERVICE PERSON (WORKER) FLUTTER APP
// worker_app/lib/main.dart
//
// Screens:
//   1. SplashScreen
//   2. LoginScreen (phone OTP)
//   3. OtpScreen
//   4. RegisterScreen (name, address, locations, services, ID proof)
//   5. HomeScreen (dashboard + incoming jobs)
//   6. JobDetailScreen
//   7. ProfileScreen (edit, toggle availability)
// ============================================================

import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

// ─────────────────────────────────────────
// CONSTANTS
// ─────────────────────────────────────────

const kBrandBlue   = Color(0xFF2563EB);
const kBrandDark   = Color(0xFF1D4ED8);
const kBrandLight  = Color(0xFFEFF6FF);
const kBgGray      = Color(0xFFF5F6FA);
const kTextDark    = Color(0xFF1A1A2E);
const kTextMuted   = Color(0xFF6B7280);
const kBorderColor = Color(0xFFE5E7EB);
const kGreen       = Color(0xFF16A34A);
const kOrange      = Color(0xFFFF6B35);

const String kBaseUrl = 'http://YOUR_SERVER_IP:8000';

const kAllLocations = [
  'Kondapur, Hyderabad', 'Gachibowli, Hyderabad', 'Madhapur, Hyderabad',
  'Banjara Hills, Hyderabad', 'Kukatpally, Hyderabad', 'Secunderabad, Hyderabad',
  'Ameerpet, Hyderabad', 'Jubilee Hills, Hyderabad', 'Begumpet, Hyderabad',
  'Dilsukhnagar, Hyderabad',
];

const kAllServices = [
  {'emoji': '❄️',  'name': 'AC'},
  {'emoji': '🧊',  'name': 'Fridge'},
  {'emoji': '🫧',  'name': 'Washing Machine'},
  {'emoji': '📟',  'name': 'Microwave Oven'},
  {'emoji': '🚿',  'name': 'Geyser'},
  {'emoji': '📺',  'name': 'TV'},
  {'emoji': '💨',  'name': 'Ceiling Fan'},
  {'emoji': '⚡',  'name': 'Electrician'},
  {'emoji': '🍽️', 'name': 'Dish Washer'},
  {'emoji': '🌡️', 'name': 'Central AC'},
  {'emoji': '🔧',  'name': 'Plumbing'},
  {'emoji': '🧹',  'name': 'Cleaning'},
  {'emoji': '🫧',  'name': 'Washing'},
  {'emoji': '👔',  'name': 'Dry Cleaning'},
  {'emoji': '💅',  'name': 'Beautician'},
  {'emoji': '💈',  'name': 'Saloon'},
];

// ─────────────────────────────────────────
// THEME
// ─────────────────────────────────────────

ThemeData kWorkerAppTheme = ThemeData(
  fontFamily: 'Nunito',
  primaryColor: kBrandBlue,
  scaffoldBackgroundColor: kBgGray,
  colorScheme: ColorScheme.fromSeed(seedColor: kBrandBlue),
  appBarTheme: const AppBarTheme(
    backgroundColor: kBrandBlue,
    foregroundColor: Colors.white,
    elevation: 0,
    titleTextStyle: TextStyle(fontFamily: 'Nunito', fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kBrandBlue,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 16),
      textStyle: const TextStyle(fontFamily: 'Nunito', fontSize: 16, fontWeight: FontWeight.w800),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorderColor, width: 1.5)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorderColor, width: 1.5)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBrandBlue, width: 2)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    hintStyle: const TextStyle(color: kTextMuted, fontFamily: 'Nunito'),
  ),
);

// ─────────────────────────────────────────
// MAIN
// ─────────────────────────────────────────

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: kBrandBlue,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const KSNWorkerApp());
}

class KSNWorkerApp extends StatelessWidget {
  const KSNWorkerApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KSN — Service Partner',
      theme: kWorkerAppTheme,
      debugShowCheckedModeBanner: false,
      home: const WorkerSplashScreen(),
    );
  }
}

// ─────────────────────────────────────────
// 1. SPLASH SCREEN
// ─────────────────────────────────────────

class WorkerSplashScreen extends StatefulWidget {
  const WorkerSplashScreen({super.key});
  @override
  State<WorkerSplashScreen> createState() => _WorkerSplashScreenState();
}

class _WorkerSplashScreenState extends State<WorkerSplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    await Future.delayed(const Duration(seconds: 2));
    final prefs    = await SharedPreferences.getInstance();
    final workerId = prefs.getInt('worker_id');
    if (!mounted) return;
    if (workerId != null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => WorkerHomeScreen(workerId: workerId)));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const WorkerLoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF1D4ED8), Color(0xFF1E3A8A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 30, offset: const Offset(0, 12))],
                  ),
                  child: const Center(child: Text('🔧', style: TextStyle(fontSize: 48))),
                ),
                const SizedBox(height: 28),
                const Text('KSN Service Partner', textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, fontFamily: 'Nunito')),
                const SizedBox(height: 10),
                Text('Earn money by providing quality service', textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15, fontFamily: 'Nunito')),
                const SizedBox(height: 48),
                const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// 2. LOGIN SCREEN
// ─────────────────────────────────────────

class WorkerLoginScreen extends StatefulWidget {
  const WorkerLoginScreen({super.key});
  @override
  State<WorkerLoginScreen> createState() => _WorkerLoginScreenState();
}

class _WorkerLoginScreenState extends State<WorkerLoginScreen> {
  final _phoneCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _sendOtp() async {
    if (_phoneCtrl.text.trim().length < 10) {
      _snack('Enter a valid 10-digit phone number'); return;
    }
    setState(() => _loading = true);
    try {
      await http.post(
        Uri.parse('$kBaseUrl/auth/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': _phoneCtrl.text.trim(), 'role': 'worker'}),
      );
    } catch (_) {}
    setState(() => _loading = false);
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => WorkerOtpScreen(phone: _phoneCtrl.text.trim()),
    ));
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        Container(
          color: kBrandBlue,
          child: SafeArea(bottom: false, child: Column(children: [
            const SizedBox(height: 32),
            const Text('🔧', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            const Text('Service Partner Login', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, fontFamily: 'Nunito')),
            const SizedBox(height: 6),
            Text('Join KSN and get job alerts', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 14, fontFamily: 'Nunito')),
            const SizedBox(height: 32),
            ClipPath(clipper: _WaveClipper(), child: Container(height: 40, color: kBgGray)),
          ])),
        ),
        Expanded(
          child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Enter Your Phone', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kTextDark, fontFamily: 'Nunito')),
              const SizedBox(height: 6),
              const Text("We'll send an OTP to verify", style: TextStyle(fontSize: 14, color: kTextMuted, fontFamily: 'Nunito')),
              const SizedBox(height: 24),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(color: Colors.white, border: Border.all(color: kBorderColor, width: 1.5), borderRadius: BorderRadius.circular(12)),
                  child: const Text('🇮🇳 +91', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Nunito')),
                ),
                const SizedBox(width: 10),
                Expanded(child: TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: const InputDecoration(hintText: '98765 43210', counterText: ''),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Nunito'),
                )),
              ]),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: _loading ? null : _sendOtp,
                child: _loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Send OTP →'),
              )),
            ],
          )),
        ),
      ]),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.quadraticBezierTo(size.width * 0.25, 0, size.width * 0.5, size.height * 0.6);
    path.quadraticBezierTo(size.width * 0.75, size.height * 1.2, size.width, size.height * 0.4);
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(_WaveClipper old) => false;
}

// ─────────────────────────────────────────
// 3. OTP SCREEN
// ─────────────────────────────────────────

class WorkerOtpScreen extends StatefulWidget {
  final String phone;
  const WorkerOtpScreen({super.key, required this.phone});
  @override
  State<WorkerOtpScreen> createState() => _WorkerOtpScreenState();
}

class _WorkerOtpScreenState extends State<WorkerOtpScreen> {
  final List<TextEditingController> _ctrl = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focus = List.generate(4, (_) => FocusNode());
  bool _loading = false;

  Future<void> _verify() async {
    final otp = _ctrl.map((c) => c.text).join();
    if (otp.length < 4) { _snack('Enter complete OTP'); return; }
    setState(() => _loading = true);
    try {
      final res = await http.post(
        Uri.parse('$kBaseUrl/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': widget.phone, 'otp_code': otp, 'role': 'worker'}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('worker_id', data['user_id']);
        await prefs.setString('worker_phone', data['phone']);
        await prefs.setString('worker_name', data['name']);
        if (!mounted) return;
        // Check if profile complete
        final profileRes = await http.get(Uri.parse('$kBaseUrl/workers/${data['user_id']}'));
        final profile    = jsonDecode(profileRes.body);
        if (profile['locations'] == null || (profile['locations'] as List).isEmpty) {
          Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => WorkerRegisterScreen(workerId: data['user_id'], phone: data['phone'])),
            (_) => false);
        } else {
          Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => WorkerHomeScreen(workerId: data['user_id'])),
            (_) => false);
        }
      } else {
        _snack(data['detail'] ?? 'Invalid OTP');
      }
    } catch (_) {
      // Demo mode: skip server
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('worker_id', 1);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => WorkerRegisterScreen(workerId: 1, phone: widget.phone)),
        (_) => false);
    }
    setState(() => _loading = false);
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Verify OTP'), leading: const BackButton()),
      body: Padding(padding: const EdgeInsets.all(28), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Enter OTP', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Nunito', color: kTextDark)),
          const SizedBox(height: 8),
          Text('Code sent to +91 ${widget.phone}', style: const TextStyle(fontSize: 14, color: kTextMuted, fontFamily: 'Nunito')),
          const SizedBox(height: 36),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(4, (i) =>
            SizedBox(width: 60, height: 68, child: TextFormField(
              controller: _ctrl[i], focusNode: _focus[i],
              keyboardType: TextInputType.number, maxLength: 1,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: kBrandBlue),
              decoration: InputDecoration(counterText: '', filled: true, fillColor: kBrandLight,
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBrandBlue, width: 2)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBrandDark, width: 2.5))),
              onChanged: (v) { if (v.isNotEmpty && i < 3) FocusScope.of(context).requestFocus(_focus[i + 1]); },
            )),
          )),
          const SizedBox(height: 32),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: _loading ? null : _verify,
            child: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Verify & Continue →'),
          )),
        ],
      )),
    );
  }
}

// ─────────────────────────────────────────
// 4. REGISTER SCREEN
// ─────────────────────────────────────────

class WorkerRegisterScreen extends StatefulWidget {
  final int workerId;
  final String phone;
  const WorkerRegisterScreen({super.key, required this.workerId, required this.phone});
  @override
  State<WorkerRegisterScreen> createState() => _WorkerRegisterScreenState();
}

class _WorkerRegisterScreenState extends State<WorkerRegisterScreen> {
  final _nameCtrl    = TextEditingController();
  final _addressCtrl = TextEditingController();
  final Set<String> _selectedLocations = {};
  final Set<String> _selectedServices  = {};
  File? _idProofFile;
  bool _loading = false;
  int _step = 0; // 0=basic, 1=locations, 2=services, 3=id proof

  Future<void> _pickIdProof() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _idProofFile = File(picked.path));
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty) { _snack('Enter your name'); return; }
    if (_selectedLocations.isEmpty)   { _snack('Select at least one location'); return; }
    if (_selectedServices.isEmpty)    { _snack('Select at least one service'); return; }
    setState(() => _loading = true);

    try {
      // Update worker profile
      await http.put(
        Uri.parse('$kBaseUrl/workers/${widget.workerId}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name':      _nameCtrl.text.trim(),
          'address':   _addressCtrl.text.trim(),
          'locations': _selectedLocations.toList(),
          'services':  _selectedServices.toList(),
        }),
      );

      // Upload ID proof if selected
      if (_idProofFile != null) {
        final req = http.MultipartRequest('POST', Uri.parse('$kBaseUrl/workers/${widget.workerId}/upload-id-proof'));
        req.files.add(await http.MultipartFile.fromPath('file', _idProofFile!.path));
        await req.send();
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('worker_name', _nameCtrl.text.trim());
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => WorkerHomeScreen(workerId: widget.workerId)),
        (_) => false);
    } catch (e) {
      _snack('Error saving profile. Check connection.');
    }
    setState(() => _loading = false);
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complete Profile')),
      body: Column(children: [
        // Step indicator
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(children: List.generate(4, (i) => Expanded(child: Row(children: [
            Expanded(child: Container(height: 4, decoration: BoxDecoration(
              color: i <= _step ? kBrandBlue : kBorderColor,
              borderRadius: BorderRadius.circular(2),
            ))),
            if (i < 3) const SizedBox(width: 6),
          ])))),
        ),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: [
          _buildStep0(), _buildStep1(), _buildStep2(), _buildStep3(),
        ][_step])),
        // Next / Submit button
        Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: _loading ? null : () {
              if (_step < 3) setState(() => _step++);
              else _submit();
            },
            child: _loading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text(_step < 3 ? 'Next →' : '✅ Complete Registration'),
          )),
        ),
      ]),
    );
  }

  Widget _buildStep0() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _stepTitle('👤 Basic Info', 'Tell us about yourself'),
    _field('Full Name *', _nameCtrl, 'Enter your full name'),
    _field('Address', _addressCtrl, 'Your home / work address', maxLines: 2),
  ]);

  Widget _buildStep1() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _stepTitle('📍 Service Locations', 'Which areas can you serve?'),
    const Text('Select all areas where you can go', style: TextStyle(fontSize: 13, color: kTextMuted, fontFamily: 'Nunito')),
    const SizedBox(height: 14),
    Wrap(spacing: 8, runSpacing: 8, children: kAllLocations.map((loc) {
      final sel = _selectedLocations.contains(loc);
      return GestureDetector(
        onTap: () => setState(() => sel ? _selectedLocations.remove(loc) : _selectedLocations.add(loc)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: sel ? kBrandLight : Colors.white,
            border: Border.all(color: sel ? kBrandBlue : kBorderColor, width: sel ? 2 : 1.5),
            borderRadius: BorderRadius.circular(40),
          ),
          child: Text(loc, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: sel ? kBrandBlue : kTextDark)),
        ),
      );
    }).toList()),
  ]);

  Widget _buildStep2() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _stepTitle('🔧 Your Services', 'What can you fix or provide?'),
    const Text('Select all services you can provide', style: TextStyle(fontSize: 13, color: kTextMuted, fontFamily: 'Nunito')),
    const SizedBox(height: 14),
    GridView.builder(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.9, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemCount: kAllServices.length,
      itemBuilder: (ctx, i) {
        final svc = kAllServices[i];
        final sel = _selectedServices.contains(svc['name']);
        return GestureDetector(
          onTap: () => setState(() => sel ? _selectedServices.remove(svc['name']) : _selectedServices.add(svc['name']!)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: sel ? kBrandLight : Colors.white,
              border: Border.all(color: sel ? kBrandBlue : kBorderColor, width: sel ? 2 : 1.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(svc['emoji']!, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 6),
              Text(svc['name']!, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: sel ? kBrandBlue : kTextDark)),
            ]),
          ),
        );
      },
    ),
  ]);

  Widget _buildStep3() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _stepTitle('🪪 ID Proof', 'Upload Aadhaar / PAN / Voter ID'),
    const Text('Required for verification. Accepted: JPG, PNG, PDF', style: TextStyle(fontSize: 13, color: kTextMuted, fontFamily: 'Nunito')),
    const SizedBox(height: 20),
    GestureDetector(
      onTap: _pickIdProof,
      child: Container(
        width: double.infinity, height: 160,
        decoration: BoxDecoration(
          color: _idProofFile != null ? kBrandLight : Colors.white,
          border: Border.all(color: _idProofFile != null ? kBrandBlue : kBorderColor, width: 2, style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(16),
        ),
        child: _idProofFile != null
          ? ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(_idProofFile!, fit: BoxFit.cover))
          : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('📁', style: TextStyle(fontSize: 40)),
              SizedBox(height: 12),
              Text('Tap to upload ID proof', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: kTextMuted)),
            ]),
      ),
    ),
    const SizedBox(height: 12),
    const Text('You can skip this now and upload later from Profile', style: TextStyle(fontSize: 12, color: kTextMuted, fontFamily: 'Nunito')),
  ]);

  Widget _stepTitle(String title, String sub) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'Nunito', color: kTextDark)),
    Text(sub, style: const TextStyle(fontSize: 13, color: kTextMuted, fontFamily: 'Nunito')),
    const SizedBox(height: 20),
  ]);

  Widget _field(String label, TextEditingController ctrl, String hint, {int maxLines = 1}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kTextDark, fontFamily: 'Nunito')),
      const SizedBox(height: 6),
      TextFormField(controller: ctrl, maxLines: maxLines, decoration: InputDecoration(hintText: hint), style: const TextStyle(fontSize: 14, fontFamily: 'Nunito')),
      const SizedBox(height: 16),
    ],
  );
}

// ─────────────────────────────────────────
// 5. HOME SCREEN (Dashboard + Job List)
// ─────────────────────────────────────────

class WorkerHomeScreen extends StatefulWidget {
  final int workerId;
  const WorkerHomeScreen({super.key, required this.workerId});
  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  int _tabIndex = 0;
  late List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      _JobsTab(workerId: widget.workerId),
      WorkerProfileScreen(workerId: widget.workerId),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        selectedItemColor: kBrandBlue,
        unselectedItemColor: kTextMuted,
        selectedLabelStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontFamily: 'Nunito'),
        items: const [
          BottomNavigationBarItem(icon: Text('💼', style: TextStyle(fontSize: 24)), label: 'Jobs'),
          BottomNavigationBarItem(icon: Text('👤', style: TextStyle(fontSize: 24)), label: 'Profile'),
        ],
      ),
    );
  }
}

class _JobsTab extends StatefulWidget {
  final int workerId;
  const _JobsTab({required this.workerId});
  @override
  State<_JobsTab> createState() => _JobsTabState();
}

class _JobsTabState extends State<_JobsTab> {
  List<dynamic> _jobs = [];
  bool _loading = true;
  String _workerName = '';
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      _workerName = prefs.getString('worker_name') ?? 'Partner';

      final jobRes = await http.get(Uri.parse('$kBaseUrl/bookings/worker/${widget.workerId}'));
      if (jobRes.statusCode == 200) {
        setState(() => _jobs = jsonDecode(jobRes.body));
      }

      final profRes = await http.get(Uri.parse('$kBaseUrl/workers/${widget.workerId}'));
      if (profRes.statusCode == 200) {
        final data = jsonDecode(profRes.body);
        setState(() => _isActive = data['is_active'] ?? true);
      }
    } catch (_) {
      // Demo: show sample jobs
      setState(() => _jobs = [
        {'id': 1, 'service_category': 'AC', 'service_type': 'Installation', 'user_name': 'Ravi Kumar', 'phone': '+91 98765 43210', 'location': 'Kondapur, Hyderabad', 'address': 'Flat 4B, Rainbow Apts', 'status': 'notified', 'created_at': DateTime.now().toIso8601String(), 'remarks': 'AC not cooling properly'},
        {'id': 2, 'service_category': 'Fridge', 'service_type': 'Not Cooling', 'user_name': 'Priya Reddy', 'phone': '+91 87654 32109', 'location': 'Gachibowli, Hyderabad', 'address': 'Plot 12, Cyber Layout', 'status': 'notified', 'created_at': DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(), 'remarks': ''},
      ]);
    }
    setState(() => _loading = false);
  }

  Future<void> _toggleActive() async {
    try {
      await http.get(Uri.parse('$kBaseUrl/workers/${widget.workerId}/toggle-active'));
      setState(() => _isActive = !_isActive);
    } catch (_) { setState(() => _isActive = !_isActive); }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: Container(
          color: kBrandBlue,
          padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Hello, $_workerName 👋', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13, fontFamily: 'Nunito')),
                const Text('Incoming Jobs', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Nunito')),
              ]),
              // Availability toggle
              GestureDetector(
                onTap: _toggleActive,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _isActive ? Colors.white : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: _isActive ? kGreen : kTextMuted, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(_isActive ? 'Available' : 'Offline',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: _isActive ? kGreen : kTextMuted)),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            // Stats row
            Row(children: [
              _statCard('💼 Total Jobs', '${_jobs.length}'),
              const SizedBox(width: 12),
              _statCard('✅ Completed', '${_jobs.where((j) => j['status'] == 'completed').length}'),
              const SizedBox(width: 12),
              _statCard('⏳ Pending', '${_jobs.where((j) => j['status'] == 'notified').length}'),
            ]),
          ]),
        )),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: _loading
            ? const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
            : _jobs.isEmpty
              ? SliverToBoxAdapter(child: Center(
                  child: Padding(padding: const EdgeInsets.only(top: 60), child: Column(children: [
                    const Text('📭', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 16),
                    const Text('No jobs yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: kTextDark)),
                    const SizedBox(height: 8),
                    Text('New jobs in your area will appear here', style: const TextStyle(fontSize: 14, color: kTextMuted, fontFamily: 'Nunito')),
                  ])),
                ))
              : SliverList(delegate: SliverChildBuilderDelegate(
                  (ctx, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _JobCard(job: _jobs[i], workerId: widget.workerId, onUpdate: _loadData),
                  ),
                  childCount: _jobs.length,
                )),
        ),
      ]),
    );
  }

  Widget _statCard(String label, String value) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
    child: Column(children: [
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'Nunito')),
      Text(label, style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 10, fontFamily: 'Nunito', fontWeight: FontWeight.w700), textAlign: TextAlign.center),
    ]),
  ));
}

// ─────────────────────────────────────────
// JOB CARD
// ─────────────────────────────────────────

class _JobCard extends StatelessWidget {
  final Map<String, dynamic> job;
  final int workerId;
  final VoidCallback onUpdate;
  const _JobCard({required this.job, required this.workerId, required this.onUpdate});

  String get _emoji {
    const map = {'AC':'❄️','Fridge':'🧊','Washing Machine':'🫧','TV':'📺','Plumbing':'🔧','Cleaning':'🧹','Beautician':'💅','Saloon':'💈','Electrician':'⚡','Geyser':'🚿'};
    return map[job['service_category']] ?? '🛠️';
  }

  @override
  Widget build(BuildContext context) {
    final status = job['status'] ?? 'notified';
    Color statusBg; Color statusFg; String statusLabel;
    switch (status) {
      case 'completed':  statusBg = const Color(0xFFD1FAE5); statusFg = const Color(0xFF065F46); statusLabel = '✅ Completed'; break;
      case 'contacted':  statusBg = const Color(0xFFDBEAFE); statusFg = const Color(0xFF1E40AF); statusLabel = '📞 Contacted'; break;
      default:           statusBg = const Color(0xFFFEF3C7); statusFg = const Color(0xFF92400E); statusLabel = '🔔 New Job';
    }

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => JobDetailScreen(job: job, workerId: workerId, onUpdate: onUpdate))),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(_emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${job['service_category']} — ${job['service_type']}',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: kTextDark)),
              Text(job['location'] ?? '', style: const TextStyle(fontSize: 12, color: kTextMuted, fontFamily: 'Nunito')),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(40)),
              child: Text(statusLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: statusFg)),
            ),
          ]),
          const Divider(height: 20),
          Row(children: [
            const Text('👤', style: TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(job['user_name'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: kTextDark)),
            const Spacer(),
            const Text('📍', style: TextStyle(fontSize: 14)),
            const SizedBox(width: 4),
            Flexible(child: Text(job['address'] ?? '', overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: kTextMuted, fontFamily: 'Nunito'))),
          ]),
          if (job['remarks'] != null && job['remarks'].toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: kBgGray, borderRadius: BorderRadius.circular(8)),
              child: Text('"${job['remarks']}"', style: const TextStyle(fontSize: 12, color: kTextMuted, fontFamily: 'Nunito', fontStyle: FontStyle.italic)),
            ),
          ],
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────
// 6. JOB DETAIL SCREEN
// ─────────────────────────────────────────

class JobDetailScreen extends StatelessWidget {
  final Map<String, dynamic> job;
  final int workerId;
  final VoidCallback onUpdate;
  const JobDetailScreen({super.key, required this.job, required this.workerId, required this.onUpdate});

  Future<void> _updateStatus(BuildContext context, String status) async {
    try {
      await http.patch(
        Uri.parse('$kBaseUrl/bookings/${job['id']}/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      );
    } catch (_) {}
    onUpdate();
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final status = job['status'] ?? 'notified';
    return Scaffold(
      appBar: AppBar(title: const Text('Job Details'), leading: const BackButton()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Service banner
          Container(
            width: double.infinity, padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: kBrandLight, borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              Text('KSN-${job['id']}', style: const TextStyle(fontSize: 12, color: kTextMuted, fontFamily: 'Nunito', fontWeight: FontWeight.w700, letterSpacing: 1)),
              const SizedBox(height: 8),
              Text('${job['service_category']} — ${job['service_type']}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'Nunito', color: kBrandBlue)),
            ]),
          ),
          const SizedBox(height: 20),

          // Customer details
          _sectionTitle('👤 Customer Details'),
          _detailRow('Name',    job['user_name'] ?? ''),
          _detailRow('Phone',   job['phone'] ?? ''),
          _detailRow('Area',    job['location'] ?? ''),
          _detailRow('Address', job['address'] ?? ''),
          if ((job['remarks'] ?? '').toString().isNotEmpty)
            _detailRow('Remarks', job['remarks']),
          const SizedBox(height: 24),

          // Call customer button
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: kGreen),
            child: Text('📞 Call Customer: ${job['phone']}'),
          )),
          const SizedBox(height: 10),

          // Status update buttons
          if (status == 'notified') ...[
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () => _updateStatus(context, 'contacted'),
              child: const Text('✅ Mark as Contacted'),
            )),
          ],
          if (status == 'contacted') ...[
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () => _updateStatus(context, 'completed'),
              child: const Text('🏁 Mark as Completed'),
            )),
          ],
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: kBorderColor, width: 2),
              foregroundColor: kTextMuted,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('← Back to Jobs', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700)),
          )),
        ]),
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kTextDark, fontFamily: 'Nunito')),
  );

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 80, child: Text(label, style: const TextStyle(fontSize: 13, color: kTextMuted, fontFamily: 'Nunito', fontWeight: FontWeight.w600))),
      const SizedBox(width: 8),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: kTextDark))),
    ]),
  );
}

// ─────────────────────────────────────────
// 7. PROFILE SCREEN
// ─────────────────────────────────────────

class WorkerProfileScreen extends StatelessWidget {
  final int workerId;
  const WorkerProfileScreen({super.key, required this.workerId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _loadProfile(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data as Map<String, dynamic>? ?? {};
        return SingleChildScrollView(
          child: Column(children: [
            Container(
              color: kBrandBlue,
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 28),
              child: Column(children: [
                Container(width: 72, height: 72,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.5), width: 3)),
                  child: const Center(child: Text('🔧', style: TextStyle(fontSize: 34))),
                ),
                const SizedBox(height: 12),
                Text(data['name'] ?? 'Worker', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Nunito')),
                const SizedBox(height: 4),
                Text(data['phone'] ?? '', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13, fontFamily: 'Nunito')),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: (data['is_verified'] == true) ? Colors.white.withOpacity(0.2) : Colors.orange.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Text(
                    (data['is_verified'] == true) ? '✅ Verified Partner' : '⏳ Pending Verification',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'Nunito'),
                  ),
                ),
              ]),
            ),
            Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Locations
              const Text('📍 My Service Areas', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: kTextDark)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 6, children: ((data['locations'] as List?) ?? []).map((loc) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: kBrandLight, borderRadius: BorderRadius.circular(40)),
                child: Text(loc.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: kBrandBlue)),
              )).toList()),
              const SizedBox(height: 20),

              // Services
              const Text('🔧 My Services', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: kTextDark)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 6, children: ((data['services'] as List?) ?? []).map((svc) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(40)),
                child: Text(svc.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: kBrandBlue)),
              )).toList()),
              const SizedBox(height: 24),

              // ID proof status
              Container(
                width: double.infinity, padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (data['id_proof_uploaded'] == true) ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(children: [
                  Text((data['id_proof_uploaded'] == true) ? '✅' : '⚠️', style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      (data['id_proof_uploaded'] == true) ? 'ID Proof Uploaded' : 'ID Proof Not Uploaded',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, fontFamily: 'Nunito',
                        color: (data['id_proof_uploaded'] == true) ? const Color(0xFF065F46) : const Color(0xFF92400E)),
                    ),
                    Text(
                      (data['id_proof_uploaded'] == true) ? 'Under review by admin' : 'Upload to get verified',
                      style: TextStyle(fontSize: 12, fontFamily: 'Nunito', color: kTextMuted),
                    ),
                  ])),
                ]),
              ),
              const SizedBox(height: 20),

              // Edit profile
              _menuItem('✏️', 'Edit Profile & Services', () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => WorkerRegisterScreen(workerId: workerId, phone: data['phone'] ?? '')))),
              _menuItem('🔔', 'Notification Settings', () {}),
              _menuItem('📞', 'Contact KSN Support', () {}),
              _menuItem('🚪', 'Logout', () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const WorkerLoginScreen()), (_) => false);
              }, destructive: true),
            ])),
          ]),
        );
      },
    );
  }

  Future<Map<String, dynamic>> _loadProfile() async {
    try {
      final res = await http.get(Uri.parse('$kBaseUrl/workers/$workerId'));
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (_) {}
    return {'name': 'Worker', 'phone': '', 'locations': [], 'services': [], 'is_verified': false, 'id_proof_uploaded': false};
  }

  Widget _menuItem(String emoji, String label, VoidCallback onTap, {bool destructive = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: destructive ? kOrange : kTextDark))),
          Text('›', style: TextStyle(fontSize: 20, color: destructive ? kOrange : kTextMuted)),
        ]),
      ),
    );
  }
}
