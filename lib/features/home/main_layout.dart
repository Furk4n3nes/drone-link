import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:drone/features/home/about_screen.dart';
import 'package:drone/features/home/home_showcase_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 1; // Varsayılan olarak Merkez: Anasayfa (Kokpit)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _currentIndex == 0
          ? const AboutScreen()
          : const HomeShowcaseScreen(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _currentIndex = 1;
          });
        },
        backgroundColor: _currentIndex == 1 ? AppColors.primaryAccent : AppColors.card,
        foregroundColor: _currentIndex == 1 ? AppColors.background : AppColors.primaryText,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.flight_takeoff, size: 28),
      ),
      bottomNavigationBar: BottomAppBar(
        color: AppColors.elevatedCard,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        height: 64,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildTabItem(
              icon: Icons.info_outline,
              label: 'Hakkında',
              index: 0,
            ),
            const SizedBox(width: 48), // FAB için boşluk
            _buildTabItem(
              icon: Icons.person_outline,
              label: 'Giriş/Kayıt',
              index: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({required IconData icon, required String label, required int index}) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppColors.primaryAccent : AppColors.mutedText;

    return InkWell(
      onTap: () {
        if (index == 2) {
          // Giriş/Kayıt butonuna basıldıysa login'e yönlendir
          context.push('/login');
        } else {
          setState(() {
            _currentIndex = index;
          });
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                color: color,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
