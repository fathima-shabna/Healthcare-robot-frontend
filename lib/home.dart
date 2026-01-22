import 'package:carepulseapp/alertlist.dart';
import 'package:carepulseapp/chatbot.dart';
import 'package:carepulseapp/login.dart';
import 'package:carepulseapp/medicalreport.dart';
import 'package:carepulseapp/predictionhistory.dart';
import 'package:carepulseapp/readings.dart';
import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final accentGradient = const LinearGradient(
      colors: [Color(0xFF00BFA5), Color(0xFF0575E6)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final media = MediaQuery.of(context);
    final double width = media.size.width;
    final double height = media.size.height;
    final bool isTablet = width >= 600 && width < 1020;
    final bool isDesktop = width >= 1020;
    final bool isMobile = width < 600;

    // UI sizing based on device type
    final double titleFontSize = isDesktop
        ? 40
        : isTablet
            ? 34
            : 28;
    final double cardHeight = isDesktop
        ? 210
        : isTablet
            ? 180
            : 70;
    final double cardIconSize = isDesktop
        ? 54
        : isTablet
            ? 46
            : 34;
    final double cardPadding = isDesktop
        ? 40
        : isTablet
            ? 28
            : 16;
    final double featureCardSpacing = isDesktop
        ? 42
        : isTablet
            ? 26
            : 14;
    final double cardTitleFont = isDesktop
        ? 24
        : isTablet
            ? 18
            : 15.5;
    final double cardSubtitleFont = isDesktop
        ? 18
        : isTablet
            ? 15
            : 12.5;

    // Card Data
    final cardData = [
      {
        'icon': Icons.description_rounded,
        'gradientColors': [const Color(0xFF43E97B), const Color(0xFF38F9D7)],
        'title': "Medical Report",
        'subtitle': "Add or View",
        'onTap': () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => MedicalReportPage()));
        },
      },
      {
        'icon': Icons.timeline_rounded,
        'gradientColors': [const Color(0xFF0575E6), const Color(0xFF00F2FE)],
        'title': "Prediction History",
        'subtitle': "Past Results",
        'onTap': () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => PredictionHistoryPage()));
        },
      },
      {
        'icon': Icons.notifications_active_rounded,
        'gradientColors': [const Color(0xFF21D4FD), const Color(0xFFB721FF)],
        'title': "Medicine Reminder",
        'subtitle': "Never Miss",
        'onTap': () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => AlertListPage(userId: lid!)));
        },
      },
      {
        'icon': Icons.read_more,
        'gradientColors': [const Color(0xFF21D4FD), const Color(0xFFB721FF)],
        'title': "Readings",
        'subtitle': "Your readings log",
        'onTap': () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => ViewReadingsPage()));
        },
      },
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton(
    backgroundColor: const Color(0xFF00BFA5),
    child: const Icon(
      Icons.smart_toy_rounded,
      color: Colors.white,
      size: 28,
    ),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const VoiceChatPage(),
        ),
      );
    },
  ),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        toolbarHeight: isDesktop
            ? 90
            : isTablet
                ? 70
                : 56,
        title: ShaderMask(
          shaderCallback: (Rect bounds) => accentGradient.createShader(bounds),
          child: Text(
            'HealthcareRobot',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: titleFontSize,
              color: Colors.white,
              letterSpacing: 1.5,
              fontFamily: 'Montserrat',
              shadows: [
                Shadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 6,
                    offset: Offset(0, 2))
              ],
            ),
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE0F7FA),
              Color(0xFFF8FBFF),
              Color(0xFFE3FCEF),
              Color(0xFFF1F8E9),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              top: isMobile ? 36 : 80,
              bottom: 25,
              left: isDesktop
                  ? width * 0.18
                  : isTablet
                      ? 60
                      : 18,
              right: isDesktop
                  ? width * 0.18
                  : isTablet
                      ? 60
                      : 18,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Welcome Card
                SizedBox(height: 50,),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28)),
                  elevation: isDesktop
                      ? 14
                      : isTablet
                          ? 8
                          : 5,
                  margin: EdgeInsets.only(bottom: isMobile ? 18 : 35),
                  color: Colors.white.withOpacity(0.925),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        vertical: isDesktop
                            ? 42
                            : isTablet
                                ? 30
                                : 23,
                        horizontal: isDesktop
                            ? 45
                            : isTablet
                                ? 32
                                : 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF05BDF8).withOpacity(0.15),
                                    Color(0xFF43E97B).withOpacity(0.13),
                                  ],
                                ),
                              ),
                              width: isDesktop
                                  ? 86
                                  : isTablet
                                      ? 62
                                      : 42,
                              height: isDesktop
                                  ? 86
                                  : isTablet
                                      ? 62
                                      : 42,
                            ),
                            Icon(
                              Icons.health_and_safety_rounded,
                              color: Color(0xFF00BFA5),
                              size: isDesktop
                                  ? 48
                                  : isTablet
                                      ? 36
                                      : 26,
                            ),
                          ],
                        ),
                        SizedBox(width: isDesktop ? 38 : isTablet ? 24 : 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SelectableText(
                                "Welcome,",
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: isDesktop
                                      ? 24
                                      : isTablet
                                          ? 19
                                          : 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Text(
                                "Your Health Hub",
                                style: TextStyle(
                                  color: Color(0xFF00BFA5),
                                  fontSize: isDesktop
                                      ? 32
                                      : isTablet
                                          ? 25
                                          : 19,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                  fontFamily: 'Montserrat',
                                  shadows: [
                                    Shadow(
                                      color: Color(0xFF00BFA5)
                                          .withOpacity(0.06),
                                      blurRadius: 4,
                                    )
                                  ],
                                ),
                              ),
                              SizedBox(height: isMobile ? 7 : 13),
                              Row(
                                children: [
                                  Icon(Icons.favorite_rounded,
                                      color: Colors.pinkAccent,
                                      size: isDesktop
                                          ? 26
                                          : isTablet
                                              ? 20
                                              : 14),
                                  SizedBox(
                                    width: 7,
                                  ),
                                  Text(
                                    "Start by selecting a service",
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: isDesktop
                                          ? 18
                                          : isTablet
                                              ? 16
                                              : 12.5,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Cards
                isDesktop
                    ? Padding(
                        padding: EdgeInsets.only(top: 30),
                        child: Row(
                          children: [
                            for (var i = 0; i < cardData.length; i++) ...[
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: i == 1 ? featureCardSpacing : 5,
                                  ),
                                  child: FeatureCardBeautiful(
                                    icon: cardData[i]['icon'] as IconData,
                                    gradientColors:
                                        cardData[i]['gradientColors']
                                            as List<Color>,
                                    title: cardData[i]['title'] as String,
                                    subtitle: cardData[i]['subtitle'] as String,
                                    onTap: cardData[i]['onTap'] as VoidCallback,
                                    cardHeight: cardHeight,
                                    iconSize: cardIconSize,
                                    cardTitleFont: cardTitleFont,
                                    cardSubtitleFont: cardSubtitleFont,
                                    cardPadding: cardPadding,
                                  ),
                                ),
                              ),
                            ]
                          ],
                        ),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.only(top: isTablet ? 24 : 8),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isTablet ? 2 : 1,
                          crossAxisSpacing: featureCardSpacing,
                          mainAxisSpacing: featureCardSpacing + 6,
                          childAspectRatio:
                              isTablet ? 1.6 : (width / (cardHeight * 3)),
                        ),
                        itemCount: cardData.length,
                        itemBuilder: (context, i) {
                          return FeatureCardBeautiful(
                            icon: cardData[i]['icon'] as IconData,
                            gradientColors: cardData[i]['gradientColors']
                                as List<Color>,
                            title: cardData[i]['title'] as String,
                            subtitle: cardData[i]['subtitle'] as String,
                            onTap: cardData[i]['onTap'] as VoidCallback,
                            cardHeight: cardHeight,
                            iconSize: cardIconSize,
                            cardTitleFont: cardTitleFont,
                            cardSubtitleFont: cardSubtitleFont,
                            cardPadding: cardPadding,
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FeatureCardBeautiful extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  // Responsive params
  final double cardHeight;
  final double iconSize;
  final double cardTitleFont;
  final double cardSubtitleFont;
  final double cardPadding;

  const FeatureCardBeautiful({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.onTap,
    required this.cardHeight,
    required this.iconSize,
    required this.cardTitleFont,
    required this.cardSubtitleFont,
    required this.cardPadding,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = Colors.white.withOpacity(0.97);

    return Material(
      borderRadius: BorderRadius.circular(27),
      elevation: 4,
      color: Colors.transparent,
      shadowColor: gradientColors.first.withOpacity(0.11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(27),
        highlightColor: gradientColors.last.withOpacity(0.1),
        splashColor: gradientColors.first.withOpacity(0.11),
        child: Container(
          height: cardHeight,
          constraints: const BoxConstraints(minWidth: 120),
          padding: EdgeInsets.all(cardPadding),
          margin: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(27),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withOpacity(0.13),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.teal.withOpacity(0.03),
                blurRadius: 1,
                offset: const Offset(0, 0),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.bottomRight,
                    end: Alignment.topLeft,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: gradientColors.first.withOpacity(0.18),
                      blurRadius: 20,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(iconSize / 2.1),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: iconSize,
                ),
              ),
              SizedBox(width: cardPadding),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: cardTitleFont,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF174242),
                        fontFamily: 'Montserrat',
                        letterSpacing: 1.0,
                        shadows: [
                          Shadow(
                            color: Colors.teal.withOpacity(0.05),
                            blurRadius: 2,
                          )
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: cardPadding * 0.2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: cardSubtitleFont,
                        color: Colors.teal[700],
                        fontWeight: FontWeight.w500,
                        letterSpacing: .43,
                        fontFamily: 'Montserrat',
                        shadows: [
                          Shadow(
                            color: Colors.teal.withOpacity(0.03),
                            blurRadius: 2,
                          )
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.grey[300],
                size: iconSize * .85,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
