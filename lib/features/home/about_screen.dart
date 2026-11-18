import 'package:flutter/material.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kapak (Hero) Alanı
          Stack(
            children: [
              Container(
                height: 300,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: const AssetImage('images/resim1.png'),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.black.withValues(alpha: 0.6),
                      BlendMode.darken,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Drone Link',
                      style: GoogleFonts.inter(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gökyüzünün Gücünü Keşfedin.',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: AppColors.primaryAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(
                  title: 'Hedefimiz',
                  content: 'Drone pilotlarının uçuş öncesi, sırası ve sonrasındaki tüm ihtiyaçlarını tek bir çatı altında toplamak. Uçuş planlamasından risk analizine, ekipman yönetiminden profesyonel portföy vitrinine kadar uzanan eksiksiz bir kokpit deneyimi sunuyoruz.',
                  imagePath: 'images/resim2.png',
                  icon: Icons.track_changes,
                  imageOnLeft: false,
                ),
                
                const SizedBox(height: 30),
                
                _buildSection(
                  title: 'Misyon',
                  content: 'Amatör ve profesyonel drone tutkunlarının gökyüzündeki güvenliğini maksimuma çıkarmak. Anlık hava durumu, NOTAM bildirimleri ve akıllı checklistlerimiz ile uçuşunuzun her saniyesini güvence altına alıyoruz.',
                  imagePath: 'images/resim4.png',
                  icon: Icons.rocket_launch,
                  imageOnLeft: true,
                ),
                
                const SizedBox(height: 30),
                
                _buildSection(
                  title: 'Vizyon',
                  content: 'Sadece bir asistan değil, gökyüzü fotoğrafçılarının en büyük küresel sosyal vitrini olmak. Drone Link üzerinden çekimlerinizi sergileyin, yeni ufuklar keşfedin ve profesyonel kariyerinizi yükseltin.',
                  imagePath: 'images/resim6.png',
                  icon: Icons.visibility,
                  imageOnLeft: false,
                ),
                
                const SizedBox(height: 40),
                
                // Bottom Logo or Signature
                Center(
                  child: Column(
                    children: [
                      const Icon(Icons.flight_takeoff, color: AppColors.primaryAccent, size: 40),
                      const SizedBox(height: 12),
                      Text(
                        '© ${DateTime.now().year} Drone Link. Tüm hakları saklıdır.',
                        style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String content,
    required String imagePath,
    required IconData icon,
    required bool imageOnLeft,
  }) {
    final textContent = Expanded(
      flex: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryAccent, size: 24),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.secondaryText,
              height: 1.5,
            ),
          ),
        ],
      ),
    );

    final imageContent = Expanded(
      flex: 2,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
          image: DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.elevatedCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryAccent.withValues(alpha: 0.1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: imageOnLeft
            ? [
                imageContent,
                const SizedBox(width: 16),
                textContent,
              ]
            : [
                textContent,
                const SizedBox(width: 16),
                imageContent,
              ],
      ),
    );
  }
}
