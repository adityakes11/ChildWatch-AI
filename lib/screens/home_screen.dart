import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/home_card.dart';
import 'alert_authorities.dart';
import 'report_missing_child_screen.dart';
import 'social_media_scan_screen.dart';
import 'report_history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _navigateWithFade(BuildContext context, Widget page) {
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 300),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE4E4),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.redAccent,
                        child: Icon(Icons.person, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "ChildWatch",
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          color: const Color(0xFF333333),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: const [
                      Icon(Icons.notifications_none,
                          color: Colors.black54, size: 28),
                      SizedBox(width: 15),
                      Icon(Icons.mic_none, color: Colors.black54, size: 28),
                    ],
                  ),
                ],
              ),
            ),

            // Cards
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: ListView(
                  padding: const EdgeInsets.only(top: 10),
                  children: [
                    HomeCard(
                      iconData: Icons.child_care, // 👶 more meaningful icon
                      label: "Report Missing Child",
                      iconColor: Colors.redAccent,
                      onTap: () => _navigateWithFade(
                        context,
                        const ReportMissingChildScreen(),
                      ),
                    ),
                    HomeCard(
                      iconData: Icons.public_outlined,
                      label: "Social Media Scan",
                      iconColor: Colors.redAccent,
                      onTap: () => _navigateWithFade(
                          context, const SocialMediaScanScreen()),
                    ),
                    HomeCard(
                      iconData: Icons.history,
                      label: "Report History",
                      iconColor: Colors.redAccent,
                      onTap: () => _navigateWithFade(
                          context, const ReportHistoryScreen()),
                    ),
                    HomeCard(
                      iconData: Icons.warning_amber_outlined,
                      label: "Alert Authorities",
                      iconColor: Colors.redAccent,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AlertAuthoritiesScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}