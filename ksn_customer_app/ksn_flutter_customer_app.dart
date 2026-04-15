// ============================================================
// KSN CONSULTING SERVICE — CUSTOMER FLUTTER APP
// All screens in one file. Split into separate files for production.
// Dependencies (pubspec.yaml):
//   flutter_map: ^6.1.0
//   latlong2: ^0.9.0
//   http: ^1.2.0
//   shared_preferences: ^2.2.2
//   image_picker: ^1.0.7
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'lib/screens/history_screen.dart';
import 'lib/screens/address_screen.dart';
import 'lib/screens/notification_screen.dart';
import 'package:url_launcher/url_launcher.dart';
// ─────────────────────────────────────────
// CONSTANTS & THEME
// ─────────────────────────────────────────
const kBrandOrange = Color(0xFFFF6B35);
const kBrandDark   = Color(0xFFE55A25);
const kBrandLight  = Color(0xFFFFF0EB);
const kBgGray      = Color(0xFFF5F6FA);
const kTextDark    = Color(0xFF1A1A2E);
const kTextMuted   = Color(0xFF6B7280);
const kBorderColor = Color(0xFFE5E7EB);
const kGreen       = Color(0xFF16A34A);

// ── Replace with your actual FastAPI server URL ──
const String kBaseUrl = 'http://YOUR_SERVER_IP:8000';

ThemeData kAppTheme = ThemeData(
  fontFamily: 'Nunito',
  primaryColor: kBrandOrange,
  scaffoldBackgroundColor: kBgGray,
  colorScheme: ColorScheme.fromSeed(seedColor: kBrandOrange),
  appBarTheme: const AppBarTheme(
    backgroundColor: kBrandOrange,
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontFamily: 'Nunito',
      fontSize: 20,
      fontWeight: FontWeight.w900,
      color: Colors.white,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kBrandOrange,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 16),
      textStyle: const TextStyle(
        fontFamily: 'Nunito',
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kBorderColor, width: 1.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kBorderColor, width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kBrandOrange, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    hintStyle: const TextStyle(color: kTextMuted, fontFamily: 'Nunito'),
  ),
);

// ─────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────

class ServiceCategory {
  final String name;
  final String emoji;
  final String groupLabel;
  final List<ServiceSubType> subTypes;
  const ServiceCategory({
    required this.name, required this.emoji,
    required this.groupLabel, required this.subTypes,
  });
}

class ServiceSubType {
  final String emoji;
  final String name;
  const ServiceSubType({required this.emoji, required this.name});
}

const kServiceCategories = <ServiceCategory>[
  // Home Appliances
  ServiceCategory(name: 'AC', emoji: '❄️', groupLabel: 'Home Appliances', subTypes: [
    ServiceSubType(emoji: '❄️', name: 'Installation'),
    ServiceSubType(emoji: '🔧', name: 'Repair / Gas Fill'),
    ServiceSubType(emoji: '🧹', name: 'Cleaning / Service'),
    ServiceSubType(emoji: '⚙️', name: 'PCB / Chip Repair'),
  ]),
  ServiceCategory(name: 'Fridge', emoji: '🧊', groupLabel: 'Home Appliances', subTypes: [
    ServiceSubType(emoji: '🧊', name: 'Not Cooling'),
    ServiceSubType(emoji: '💧', name: 'Water Leakage'),
    ServiceSubType(emoji: '⚙️', name: 'PCB Repair'),
    ServiceSubType(emoji: '🔧', name: 'General Service'),
  ]),
  ServiceCategory(name: 'Washing Machine', emoji: '🫧', groupLabel: 'Home Appliances', subTypes: [
    ServiceSubType(emoji: '🫧', name: 'Not Spinning'),
    ServiceSubType(emoji: '💧', name: 'Water Not Draining'),
    ServiceSubType(emoji: '⚙️', name: 'PCB Repair'),
    ServiceSubType(emoji: '🔧', name: 'Installation'),
  ]),
  ServiceCategory(name: 'Microwave Oven', emoji: '📟', groupLabel: 'Home Appliances', subTypes: [
    ServiceSubType(emoji: '📟', name: 'Not Heating'),
    ServiceSubType(emoji: '💡', name: 'Display Issue'),
    ServiceSubType(emoji: '⚙️', name: 'PCB Repair'),
    ServiceSubType(emoji: '🔧', name: 'General Service'),
  ]),
  ServiceCategory(name: 'Geyser', emoji: '🚿', groupLabel: 'Home Appliances', subTypes: [
    ServiceSubType(emoji: '🚿', name: 'Installation'),
    ServiceSubType(emoji: '🔥', name: 'Not Heating'),
    ServiceSubType(emoji: '💧', name: 'Leakage Fix'),
    ServiceSubType(emoji: '🔧', name: 'Repair'),
  ]),
  ServiceCategory(name: 'TV', emoji: '📺', groupLabel: 'Home Appliances', subTypes: [
    ServiceSubType(emoji: '📺', name: 'No Display'),
    ServiceSubType(emoji: '🔊', name: 'No Sound'),
    ServiceSubType(emoji: '📡', name: 'Installation'),
    ServiceSubType(emoji: '⚙️', name: 'PCB Repair'),
  ]),
  ServiceCategory(name: 'Ceiling Fan', emoji: '💨', groupLabel: 'Home Appliances', subTypes: [
    ServiceSubType(emoji: '💨', name: 'Installation'),
    ServiceSubType(emoji: '🔧', name: 'Repair'),
    ServiceSubType(emoji: '⚡', name: 'Regulator Fix'),
    ServiceSubType(emoji: '🔄', name: 'Replacement'),
  ]),
  ServiceCategory(name: 'Electrician', emoji: '⚡', groupLabel: 'Home Appliances', subTypes: [
    ServiceSubType(emoji: '⚡', name: 'Wiring'),
    ServiceSubType(emoji: '💡', name: 'Switchboard'),
    ServiceSubType(emoji: '🔌', name: 'Appliance Fitting'),
    ServiceSubType(emoji: '🛠️', name: 'Short Circuit Fix'),
  ]),
  ServiceCategory(name: 'Dish Washer', emoji: '🍽️', groupLabel: 'Home Appliances', subTypes: [
    ServiceSubType(emoji: '🍽️', name: 'Not Cleaning'),
    ServiceSubType(emoji: '💧', name: 'Leakage'),
    ServiceSubType(emoji: '⚙️', name: 'PCB Repair'),
    ServiceSubType(emoji: '🔧', name: 'Installation'),
  ]),
  ServiceCategory(name: 'Central AC', emoji: '🌡️', groupLabel: 'Home Appliances', subTypes: [
    ServiceSubType(emoji: '🌡️', name: 'Installation'),
    ServiceSubType(emoji: '🔧', name: 'Maintenance'),
    ServiceSubType(emoji: '❄️', name: 'Not Cooling'),
    ServiceSubType(emoji: '⚙️', name: 'PCB Repair'),
  ]),
  // Home Care
  ServiceCategory(name: 'Plumbing', emoji: '🔧', groupLabel: 'Home Care', subTypes: [
    ServiceSubType(emoji: '🚰', name: 'Tap / Faucet Fix'),
    ServiceSubType(emoji: '💧', name: 'Pipe Leakage'),
    ServiceSubType(emoji: '🚽', name: 'Toilet / WC'),
    ServiceSubType(emoji: '🪣', name: 'Drainage Block'),
  ]),
  ServiceCategory(name: 'Cleaning', emoji: '🧹', groupLabel: 'Home Care', subTypes: [
    ServiceSubType(emoji: '🏠', name: 'Full House Clean'),
    ServiceSubType(emoji: '🪟', name: 'Sofa / Carpet'),
    ServiceSubType(emoji: '🪣', name: 'Kitchen Deep Clean'),
    ServiceSubType(emoji: '🛁', name: 'Bathroom Clean'),
  ]),
  ServiceCategory(name: 'Washing', emoji: '🫧', groupLabel: 'Home Care', subTypes: [
    ServiceSubType(emoji: '👕', name: 'Clothes Washing'),
    ServiceSubType(emoji: '🛏️', name: 'Bedsheets / Curtains'),
    ServiceSubType(emoji: '🧥', name: 'Heavy Fabric'),
    ServiceSubType(emoji: '🧴', name: 'Stain Removal'),
  ]),
  // Human Care
  ServiceCategory(name: 'Dry Cleaning', emoji: '👔', groupLabel: 'Human Care', subTypes: [
    ServiceSubType(emoji: '👔', name: 'Shirts / Trousers'),
    ServiceSubType(emoji: '🧥', name: 'Jackets / Coats'),
    ServiceSubType(emoji: '👗', name: 'Sarees / Suits'),
    ServiceSubType(emoji: '🎒', name: 'Bags / Upholstery'),
  ]),
  ServiceCategory(name: 'Beautician', emoji: '💅', groupLabel: 'Human Care', subTypes: [
    ServiceSubType(emoji: '💅', name: 'Manicure / Pedicure'),
    ServiceSubType(emoji: '💄', name: 'Facial / Cleanup'),
    ServiceSubType(emoji: '💇', name: 'Hair Styling'),
    ServiceSubType(emoji: '🌸', name: 'Bridal Package'),
  ]),
  ServiceCategory(name: 'Saloon', emoji: '💈', groupLabel: 'Human Care', subTypes: [
    ServiceSubType(emoji: '💈', name: 'Haircut'),
    ServiceSubType(emoji: '🪒', name: 'Shave / Trim'),
    ServiceSubType(emoji: '🧴', name: 'Hair Color'),
    ServiceSubType(emoji: '💆', name: 'Head Massage'),
  ]),
];

const kLocations = [
  'Kondapur, Hyderabad',
  'Gachibowli, Hyderabad',
  'Madhapur, Hyderabad',
  'Banjara Hills, Hyderabad',
  'Kukatpally, Hyderabad',
  'Secunderabad, Hyderabad',
  'Ameerpet, Hyderabad',
  'Jubilee Hills, Hyderabad',
  'Begumpet, Hyderabad',
  'Dilsukhnagar, Hyderabad',
];

// ─────────────────────────────────────────
// MAIN
// ─────────────────────────────────────────

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: kBrandOrange,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const KSNApp());
}

class KSNApp extends StatelessWidget {
  const KSNApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'One Deal Service',
      theme: kAppTheme,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}

// ─────────────────────────────────────────
// 1. SPLASH SCREEN
// ─────────────────────────────────────────

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    await Future.delayed(const Duration(seconds: 2));
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('user_phone');
    if (!mounted) return;
    if (phone != null && phone.isNotEmpty) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF6B35), Color(0xFFFF4500), Color(0xFFC0392B)],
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
                  child: const Center(child: Text('🛠️', style: TextStyle(fontSize: 48))),
                ),
                const SizedBox(height: 28),
                const Text(
                  'One Deal\nService',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, fontFamily: 'Nunito', height: 1.2),
                ),
                const SizedBox(height: 12),
                Text(
                  'Home appliances · Home care · Human care',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15, fontFamily: 'Nunito'),
                ),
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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _sendOtp() async {
    if (_phoneCtrl.text.trim().length < 10) {
      _showSnack('Enter a valid 10-digit phone number');
      return;
    }
    setState(() => _loading = true);
    // TODO: call FastAPI /auth/send-otp with phone number
    await Future.delayed(const Duration(seconds: 1)); // simulated delay
    setState(() => _loading = false);
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => OtpScreen(phone: '+91 ${_phoneCtrl.text.trim()}'),
    ));
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Orange top with wave
          Container(
            color: kBrandOrange,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  const Text('📱', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 16),
                  const Text('Welcome!', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, fontFamily: 'Nunito')),
                  const SizedBox(height: 6),
                  Text('Enter your phone to continue', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15, fontFamily: 'Nunito')),
                  const SizedBox(height: 32),
                  // Wave
                  ClipPath(
                    clipper: _WaveClipper(),
                    child: Container(height: 40, color: kBgGray),
                  ),
                ],
              ),
            ),
          ),
          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Enter Phone Number', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kTextDark, fontFamily: 'Nunito')),
                  const SizedBox(height: 6),
                  const Text("We'll send you a one-time OTP", style: TextStyle(fontSize: 14, color: kTextMuted, fontFamily: 'Nunito')),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: kBorderColor, width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('🇮🇳 +91', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Nunito')),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          decoration: const InputDecoration(hintText: '98765 43210', counterText: ''),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Nunito'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _sendOtp,
                      child: _loading
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Send OTP →'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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

class OtpScreen extends StatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _otpCtrl = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focus = List.generate(4, (_) => FocusNode());
  bool _loading = false;

  Future<void> _verify() async {
    final otp = _otpCtrl.map((c) => c.text).join();
    if (otp.length < 4) { _showSnack('Enter complete OTP'); return; }
    setState(() => _loading = true);
    // TODO: call FastAPI /auth/verify-otp
    await Future.delayed(const Duration(seconds: 1));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_phone', widget.phone);
    setState(() => _loading = false);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Verify OTP'), leading: const BackButton()),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            const Text('Enter OTP', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Nunito', color: kTextDark)),
            const SizedBox(height: 8),
            Text('Code sent to ${widget.phone}', style: const TextStyle(fontSize: 14, color: kTextMuted, fontFamily: 'Nunito')),
            const SizedBox(height: 36),
            // 4 boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (i) => SizedBox(
                width: 60, height: 68,
                child: TextFormField(
                  controller: _otpCtrl[i],
                  focusNode: _focus[i],
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: kBrandOrange),
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: kBrandLight,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: kBrandOrange, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: kBrandDark, width: 2.5),
                    ),
                  ),
                  onChanged: (v) {
                    if (v.isNotEmpty && i < 3) {
                      FocusScope.of(context).requestFocus(_focus[i + 1]);
                    }
                  },
                ),
              )),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () {},
                child: const Text('Resend OTP', style: TextStyle(color: kBrandOrange, fontFamily: 'Nunito', fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _verify,
                child: _loading
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Verify & Continue →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// 4. HOME SCREEN
// ─────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;

  static const _tabs = [
    _HomeTab(),
    BookingHistoryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        selectedItemColor: kBrandOrange,
        unselectedItemColor: kTextMuted,
        selectedLabelStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontFamily: 'Nunito'),
        items: const [
          BottomNavigationBarItem(icon: Text('🏠', style: TextStyle(fontSize: 24)), label: 'Home'),
          BottomNavigationBarItem(icon: Text('📋', style: TextStyle(fontSize: 24)), label: 'Bookings'),
          BottomNavigationBarItem(icon: Text('👤', style: TextStyle(fontSize: 24)), label: 'Profile'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<ServiceCategory>>{};
    for (final cat in kServiceCategories) {
      grouped.putIfAbsent(cat.groupLabel, () => []).add(cat);
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            color: kBrandOrange,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), borderRadius: BorderRadius.circular(10)),
                    child: const Center(child: Text('🛠️', style: TextStyle(fontSize: 20))),
                  ),
                  const SizedBox(width: 10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Good morning 👋', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13, fontFamily: 'Nunito')),
                    const Text('What do you need?', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'Nunito')),
                  ]),
                ]),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: const Row(children: [
                    Text('🔍', style: TextStyle(fontSize: 18)),
                    SizedBox(width: 10),
                    Text('Search for a service...', style: TextStyle(color: kTextMuted, fontSize: 14, fontFamily: 'Nunito')),
                  ]),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final groups = grouped.entries.toList();
                final entry = groups[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(entry.key, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kTextDark, fontFamily: 'Nunito')),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 0.9,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: entry.value.length,
                      itemBuilder: (ctx, i) {
                        final cat = entry.value[i];
                        return _ServiceCategoryCard(category: cat);
                      },
                    ),
                  ],
                );
              },
              childCount: grouped.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceCategoryCard extends StatelessWidget {
  final ServiceCategory category;
  const _ServiceCategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => SubServiceScreen(category: category),
      )),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 2))],
        ),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(category.emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(category.name, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kTextDark, fontFamily: 'Nunito', height: 1.3)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// 5. SUB-SERVICE SCREEN
// ─────────────────────────────────────────

class SubServiceScreen extends StatefulWidget {
  final ServiceCategory category;
  const SubServiceScreen({super.key, required this.category});
  @override
  State<SubServiceScreen> createState() => _SubServiceScreenState();
}

class _SubServiceScreenState extends State<SubServiceScreen> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        leading: const BackButton(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select type of service', style: TextStyle(fontSize: 14, color: kTextMuted, fontFamily: 'Nunito')),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, childAspectRatio: 1.4,
                  crossAxisSpacing: 12, mainAxisSpacing: 12,
                ),
                itemCount: widget.category.subTypes.length,
                itemBuilder: (ctx, i) {
                  final sub = widget.category.subTypes[i];
                  final sel = i == _selected;
                  return GestureDetector(
                    onTap: () => setState(() => _selected = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: sel ? kBrandLight : Colors.white,
                        border: Border.all(color: sel ? kBrandOrange : kBorderColor, width: sel ? 2 : 1.5),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(sub.emoji, style: const TextStyle(fontSize: 30)),
                        const SizedBox(height: 8),
                        Text(sub.name, textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'Nunito',
                            color: sel ? kBrandOrange : kTextDark)),
                      ]),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => BookingFormScreen(
                    category: widget.category,
                    subType: widget.category.subTypes[_selected],
                  ),
                )),
                child: const Text('Next: Fill Details →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// 6. BOOKING FORM SCREEN
// ─────────────────────────────────────────

class BookingFormScreen extends StatefulWidget {
  final ServiceCategory category;
  final ServiceSubType subType;
  const BookingFormScreen({super.key, required this.category, required this.subType});
  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _nameCtrl    = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  String _selectedLocation = kLocations.first;
  bool _loading = false;

  Future<void> _submitBooking() async {
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty || _addressCtrl.text.trim().isEmpty) {
      _showSnack('Please fill all required fields');
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await http.post(
        Uri.parse('$kBaseUrl/bookings/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_name':         _nameCtrl.text.trim(),
          'phone':             _phoneCtrl.text.trim(),
          'location':          _selectedLocation,
          'address':           _addressCtrl.text.trim(),
          'service_category':  widget.category.name,
          'service_type':      widget.subType.name,
          'remarks':           _remarksCtrl.text.trim(),
        }),
      );
      setState(() => _loading = false);
      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        if (!mounted) return;
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => ConfirmationScreen(
            bookingId: data['booking_id'].toString(),
            service: '${widget.category.name} — ${widget.subType.name}',
            location: _selectedLocation,
          ),
        ));
      } else {
        _showSnack('Something went wrong. Try again.');
      }
    } catch (e) {
      setState(() => _loading = false);
      _showSnack('Cannot connect to server. Check internet.');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg, style: const TextStyle(fontFamily: 'Nunito'))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Service'),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Service badge
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: kBrandLight, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                Text(widget.category.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.category.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: kBrandOrange)),
                  Text(widget.subType.name, style: const TextStyle(fontSize: 13, color: kTextMuted, fontFamily: 'Nunito')),
                ]),
              ]),
            ),
            const SizedBox(height: 20),

            _field('👤 Your Name', _nameCtrl, 'Enter your full name'),
            _field('📱 Phone Number', _phoneCtrl, '+91 XXXXX XXXXX', type: TextInputType.phone),

            // Location dropdown
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text('📍 Select Area / Location', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kTextDark, fontFamily: 'Nunito')),
              ),
            ),
            DropdownButtonFormField<String>(
              value: _selectedLocation,
              decoration: const InputDecoration(),
              style: const TextStyle(fontSize: 14, fontFamily: 'Nunito', color: kTextDark),
              items: kLocations.map((loc) => DropdownMenuItem(value: loc, child: Text(loc))).toList(),
              onChanged: (v) => setState(() => _selectedLocation = v!),
            ),
            const SizedBox(height: 16),

            // Map stub (replace with flutter_map widget)
            Container(
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFFB2DFDB),
              ),
              child: Stack(
                children: [
                  // Grid lines (simulated map)
                  ...List.generate(5, (i) => Positioned(
                    top: i * 28.0, left: 0, right: 0,
                    child: Container(height: 1, color: Colors.white.withOpacity(0.3)),
                  )),
                  ...List.generate(8, (i) => Positioned(
                    left: i * 44.0, top: 0, bottom: 0,
                    child: Container(width: 1, color: Colors.white.withOpacity(0.3)),
                  )),
                  const Center(child: Text('📍', style: TextStyle(fontSize: 40))),
                  Positioned(
                    bottom: 8, right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                      child: const Text('Tap to move pin', style: TextStyle(fontSize: 11, fontFamily: 'Nunito', fontWeight: FontWeight.w700, color: kTextMuted)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            _field('🏠 Full Address', _addressCtrl, 'Flat no, Building, Street...'),
            _field('📝 Remarks (optional)', _remarksCtrl, 'Describe the problem in detail...', maxLines: 3),

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submitBooking,
                child: _loading
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('🚀 Submit Request'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint, {TextInputType type = TextInputType.text, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kTextDark, fontFamily: 'Nunito')),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          maxLines: maxLines,
          decoration: InputDecoration(hintText: hint),
          style: const TextStyle(fontSize: 14, fontFamily: 'Nunito'),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ─────────────────────────────────────────
// 7. CONFIRMATION SCREEN
// ─────────────────────────────────────────

class ConfirmationScreen extends StatelessWidget {
  final String bookingId;
  final String service;
  final String location;
  const ConfirmationScreen({super.key, required this.bookingId, required this.service, required this.location});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgGray,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [kGreen, Color(0xFF0D9488)]),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: kGreen.withOpacity(0.35), blurRadius: 32, offset: const Offset(0, 12))],
                ),
                child: const Center(child: Text('✅', style: TextStyle(fontSize: 48))),
              ),
              const SizedBox(height: 24),
              const Text('Request Sent!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, fontFamily: 'Nunito', color: kTextDark)),
              const SizedBox(height: 10),
              const Text(
                'Service persons in your area have been notified via SMS. They will contact you shortly.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: kTextMuted, fontFamily: 'Nunito', height: 1.6),
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16)]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('BOOKING REFERENCE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kTextMuted, fontFamily: 'Nunito', letterSpacing: 1)),
                    Text('KSN-$bookingId', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: kBrandOrange, fontFamily: 'Nunito', letterSpacing: 2)),
                    const Divider(height: 24),
                    _row('Service', service),
                    _row('Location', location),
                    _row('Status', '⏳ Finding Worker'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: () => Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false),
                child: const Text('🏠 Back to Home'),
              )),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, child: OutlinedButton(
                onPressed: () => Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: kBrandOrange, width: 2),
                  foregroundColor: kBrandOrange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  textStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15),
                ),
                child: const Text('📋 View My Bookings'),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String key, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(key, style: const TextStyle(fontSize: 13, color: kTextMuted, fontFamily: 'Nunito', fontWeight: FontWeight.w600)),
        Text(val, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: kTextDark)),
      ]),
    );
  }
}

// ─────────────────────────────────────────
// 8. BOOKING HISTORY SCREEN
// ─────────────────────────────────────────

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _HistoryCard(emoji: '❄️', service: 'AC Installation', sub: 'Kondapur', date: 'Today', status: 'pending'),
          SizedBox(height: 12),
          _HistoryCard(emoji: '🔧', service: 'Plumbing — Leakage Fix', sub: 'Kondapur', date: '2 days ago', status: 'contacted'),
          SizedBox(height: 12),
          _HistoryCard(emoji: '📺', service: 'TV Repair — No Display', sub: 'Kondapur', date: '1 week ago', status: 'done'),
          SizedBox(height: 12),
          _HistoryCard(emoji: '💈', service: 'Saloon — Haircut', sub: 'Kondapur', date: '2 weeks ago', status: 'done'),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final String emoji, service, sub, date, status;
  const _HistoryCard({required this.emoji, required this.service, required this.sub, required this.date, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg; Color fg; String label;
    switch (status) {
      case 'pending':   bg = const Color(0xFFFEF3C7); fg = const Color(0xFF92400E); label = '⏳ Finding Worker'; break;
      case 'contacted': bg = const Color(0xFFD1FAE5); fg = const Color(0xFF065F46); label = '📞 Worker Contacted'; break;
      default:          bg = const Color(0xFFDBEAFE); fg = const Color(0xFF1E40AF); label = '✅ Completed';
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('$emoji $service', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: kTextDark)),
            Text(date, style: const TextStyle(fontSize: 12, color: kTextMuted, fontFamily: 'Nunito')),
          ]),
          Text(sub, style: const TextStyle(fontSize: 13, color: kTextMuted, fontFamily: 'Nunito')),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(40)),
            child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, fontFamily: 'Nunito', color: fg)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// 9. PROFILE SCREEN
// ─────────────────────────────────────────

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: kBrandOrange,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            child: Column(children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.5), width: 3),
                ),
                child: const Center(child: Text('👤', style: TextStyle(fontSize: 34))),
              ),
              const SizedBox(height: 12),
              const Text('Ravi Kumar', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Nunito')),
              const SizedBox(height: 4),
              Text('+91 98765 43210 · Kondapur', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13, fontFamily: 'Nunito')),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _MenuItem(
                  emoji: '📋',
                  label: 'My Bookingssssss11',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HistoryScreen(),
                      ),
                    );
                  },
                ),

                _MenuItem(
                  emoji: '📍',
                  label: 'Saved Addresses',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddressScreen(), // create this screen
                      ),
                    );
                  },
                ),

                _MenuItem(
                  emoji: '🔔',
                  label: 'Notifications',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationScreen(), // create this
                      ),
                    );
                  },
                ),

                _MenuItem(
                  emoji: '📞',
                  label: 'Contact Support',
                  onTap: () async {
                    final url = Uri.parse("https://wa.me/919876543210"); // your number
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    }
                  },
                ),

                _MenuItem(
                  emoji: '🌐',
                  label: 'Language / భాష',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Coming soon')),
                    );
                  },
                ),

                _MenuItem(
                  emoji: '🚪',
                  label: 'Logout',
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.remove('user_phone');

                    if (!context.mounted) return;

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (_) => false,
                    );
                  },
                  isDestructive: true,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final String emoji, label;
  final VoidCallback onTap;
  final bool isDestructive;
  const _MenuItem({required this.emoji, required this.label, required this.onTap, this.isDestructive = false});

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? kBrandDark : kTextDark;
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
          Expanded(child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: color))),
          Text('›', style: TextStyle(fontSize: 20, color: color)),
        ]),
      ),
    );
  }
}
