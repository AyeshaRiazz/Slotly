import 'package:flutter/material.dart';
import 'admin_login.dart';
import 'admin_dashboard.dart';
import '../services/firebase_service.dart'; // Import our REST API service
import 'patientLogin.dart';
class HomeScreen extends StatelessWidget {
  // Main theme colors
  final Color primaryColor = Color(0xFFED7D6D); // Coral
  final Color secondaryColor = Color(0xFF6AB1AB); // Teal
  final Color primaryLight = Color(0xFFF9E7E5);
  final Color secondaryLight = Color(0xFFD8F0EE);
  final Color backgroundColor = Color(0xFFFAFAFA);
  final Color textColor = Color(0xFF333333);
  final Color subtleGray = Color(0xFF666666);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: Row(
          children: [
            Icon(Icons.medical_services_outlined, color: primaryColor, size: 28),
            SizedBox(width: 8),
            Text(
              "Slotly",
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w800,
                fontSize: 26,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(width: 8),
          // Clickable Admin Button
          _customButton(
            context: context,
            icon: Icons.admin_panel_settings,
            label: "Admin",
            colors: [primaryColor, Color(0xFFE56A5A)],
            onTap: () async {
              // Check if admin is logged in using our FirebaseService
              bool isLoggedIn = await FirebaseService.isAdminLoggedIn();

              if (isLoggedIn) {
                // Already logged in → go to dashboard
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AdminDashboard()),
                );
              } else {
                // Not logged in → go to login
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AdminLoginScreen()),
                );
              }
            },
          ),
          SizedBox(width: 10),
          // Patient Button (static for now)
          _customButton(
            context: context,
            icon: Icons.person_outline,
            label: "Patient",
            colors: [secondaryColor, Color(0xFF5A9A94)],
            onTap: () {
              // Navigate to Patient Login Screen
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PatientLoginScreen()),
              );
            },
          ),
          SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Section
            _heroSection(),
            SizedBox(height: 48),
            // About Section
            _aboutSection(),
            SizedBox(height: 48),
            // Our Team Section
            _teamSection(),
            SizedBox(height: 40),
            // FAQ Section
            _faqSection(),
            SizedBox(height: 40),
            // Footer
            _footer(),
          ],
        ),
      ),
    );
  }

  // ================= Custom Widgets ==================

  Widget _customButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: colors[0].withOpacity(0.15), blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors[0].withOpacity(0.2), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 16),
              SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroSection() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [primaryLight.withOpacity(0.7), secondaryLight.withOpacity(0.4), backgroundColor.withOpacity(0.1)],
        ),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _floatingIcon(Icons.access_time_filled, primaryColor),
              _floatingIcon(Icons.calendar_today, secondaryColor),
              _floatingIcon(Icons.health_and_safety, primaryColor),
            ],
          ),
          SizedBox(height: 10),
          // Hero Image
          Container(
            width: 300,
            height: 300,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(right: 20, top: 20, child: _circle(primaryColor, 80)),
                Positioned(left: 10, bottom: 30, child: _circle(secondaryColor, 60)),
                Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [primaryColor, secondaryColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 30, spreadRadius: 5, offset: Offset(0, 10))],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          image: DecorationImage(
                            image: AssetImage("assets/doctor.png"),
                            fit: BoxFit.cover,
                            scale: 1.2,
                          ),
                        ),
                      ),
                      Container(
                        width: 255,
                        height: 255,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 40,
                  right: 20,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: Offset(0, 4))],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified, color: secondaryColor, size: 14),
                        SizedBox(width: 4),
                        Text(
                          "24/7 Available",
                          style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 32),
          _heroHeadline(),
          SizedBox(height: 16),
          _heroStats(),
          SizedBox(height: 32),
          _heroCTAButton(),
          SizedBox(height: 24),
          _trustedHospitals(),
        ],
      ),
    );
  }

  Widget _circle(Color color, double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.1)),
  );

  Widget _floatingIcon(IconData icon, Color color) => Container(
    width: 50,
    height: 50,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white,
      boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 15, spreadRadius: 2, offset: Offset(0, 5))],
    ),
    child: Icon(icon, color: color, size: 24),
  );

  Widget _heroHeadline() => Container(
    constraints: BoxConstraints(maxWidth: 600),
    child: RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: [
          TextSpan(
            text: "Your Health,\n",
            style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: textColor, height: 1.1, letterSpacing: -1),
          ),
          TextSpan(
            text: "Our ",
            style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: textColor, height: 1.1, letterSpacing: -1),
          ),
          TextSpan(
            text: "Priority",
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w900,
              color: primaryColor,
              height: 1.1,
              letterSpacing: -1,
              shadows: [Shadow(color: primaryColor.withOpacity(0.2), blurRadius: 10, offset: Offset(0, 2))],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _heroStats() => Container(
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.7),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(0.8), width: 1),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: Offset(0, 5))],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _statItem("50+", "Doctors", Icons.medical_services),
        _divider(),
        _statItem("24/7", "Support", Icons.support_agent),
        _divider(),
        _statItem("100%", "Secure", Icons.verified_user),
      ],
    ),
  );

  Widget _heroCTAButton() => Center(
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: secondaryColor.withOpacity(0.4), blurRadius: 20, spreadRadius: 3, offset: Offset(0, 6))],
      ),
      child: ElevatedButton(
        onPressed: () {
          // Static button - no action
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: secondaryColor,
          padding: EdgeInsets.symmetric(horizontal: 48, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 0,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search, color: Colors.white, size: 22),
            SizedBox(width: 12),
            Text(
              "Find a Doctor",
              style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _trustedHospitals() => Container(
    padding: EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        Text(
          "Trusted by leading hospitals",
          style: TextStyle(color: subtleGray, fontSize: 14, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _hospitalLogo("AMC"),
            SizedBox(width: 20),
            _hospitalLogo("CITY"),
            SizedBox(width: 20),
            _hospitalLogo("MED"),
          ],
        ),
      ],
    ),
  );

  Widget _aboutSection() => Container(
    padding: EdgeInsets.symmetric(horizontal: 28),
    child: Column(
      children: [
        _enhancedSectionTitle("About Slotly", primaryColor),
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: Offset(0, 4))],
          ),
          child: Text(
            "Slotly is your bridge to better health. Patients can seamlessly browse doctors, check real-time availability, and manage appointments with a few taps. Administrators have dedicated tools to manage records, update schedules, and oversee the entire booking ecosystem.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16.5, color: textColor, height: 1.7, fontWeight: FontWeight.w400),
          ),
        ),
      ],
    ),
  );

  Widget _teamSection() => Container(
    padding: EdgeInsets.symmetric(horizontal: 24),
    child: Column(
      children: [
        _enhancedSectionTitle("Our Team", secondaryColor),
        SizedBox(height: 16),
        Text(
          "Dedicated professionals managing your healthcare experience",
          textAlign: TextAlign.center,
          style: TextStyle(color: subtleGray, fontSize: 15),
        ),
        SizedBox(height: 24),
      ],
    ),
  );

  Widget _faqSection() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        _enhancedSectionTitle("Frequently Asked Questions", primaryColor),
        SizedBox(height: 20),
        _enhancedFaqTile(
          "How do I book an appointment?",
          "Simply register as a patient, choose a doctor, and select an available time slot. Confirmation will be sent immediately.",
          secondaryColor,
        ),
        SizedBox(height: 8),
        _enhancedFaqTile(
          "Is booking free?",
          "Yes, using the Slotly platform to book and manage appointments is completely free for patients.",
          secondaryColor,
        ),
        SizedBox(height: 8),
        _enhancedFaqTile(
          "How do I register as an admin?",
          "Admin accounts are exclusively provisioned by the system administrators for authorized personnel.",
          secondaryColor,
        ),
      ],
    ),
  );

  Widget _footer() => Container(
    padding: EdgeInsets.symmetric(vertical: 36, horizontal: 24),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [primaryColor, secondaryColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
    ),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medical_services_outlined, color: Colors.white, size: 28),
            SizedBox(width: 10),
            Text(
              "Slotly",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 26),
            ),
          ],
        ),
        SizedBox(height: 24),
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.email_outlined, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text(
                    "support@slotly.com",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.phone_outlined, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text(
                    "+1 (555) 123-4567",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _socialIcon(Icons.facebook, Colors.white),
            SizedBox(width: 16),
            _socialIcon(Icons.wechat, Colors.white),
            SizedBox(width: 16),
            _socialIcon(Icons.camera_alt, Colors.white),
            SizedBox(width: 16),
            _socialIcon(Icons.link, Colors.white),
          ],
        ),
        SizedBox(height: 24),
        Divider(color: Colors.white.withOpacity(0.4), thickness: 1),
        SizedBox(height: 20),
        Text(
          "© 2025 Slotly. All rights reserved.",
          style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 15, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 6),
        Text(
          "Your Health, Our Priority",
          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, fontStyle: FontStyle.italic),
        ),
      ],
    ),
  );

  // Reused helper methods
  Widget _statItem(String value, String label, IconData icon) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: secondaryColor, size: 20),
      SizedBox(height: 4),
      Text(
        value,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textColor),
      ),
      SizedBox(height: 2),
      Text(
        label,
        style: TextStyle(fontSize: 12, color: subtleGray, fontWeight: FontWeight.w500),
      ),
    ],
  );

  Widget _divider() => Container(width: 1, height: 30, color: Colors.grey.withOpacity(0.2));

  Widget _hospitalLogo(String name) => Container(
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 3))],
      border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1),
    ),
    child: Text(
      name,
      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: secondaryColor, letterSpacing: 1),
    ),
  );

  Widget _enhancedSectionTitle(String title, Color color) => Column(
    children: [
      Text(
        title,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color, letterSpacing: -0.5),
      ),
      SizedBox(height: 8),
      Container(
        width: 60,
        height: 4,
        decoration: BoxDecoration(color: color.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
      ),
    ],
  );

  Widget _enhancedFaqTile(String title, String desc, Color color) => Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ExpansionTile(
      tilePadding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(Icons.question_mark, color: color, size: 18),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, color: textColor, fontSize: 16),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Text(
            desc,
            style: TextStyle(color: subtleGray, fontSize: 15, height: 1.5, fontWeight: FontWeight.w400),
          ),
        ),
      ],
    ),
  );

  Widget _socialIcon(IconData icon, Color color) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withOpacity(0.2),
      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
    ),
    child: IconButton(
      icon: Icon(icon, size: 22, color: color),
      onPressed: () {},
      padding: EdgeInsets.zero,
    ),
  );
}