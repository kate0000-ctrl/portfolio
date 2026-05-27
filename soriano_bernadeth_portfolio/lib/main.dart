import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bernadeth Soriano - Portfolio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00D4FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Courier',
      ),
      home: const PortfolioHome(),
    );
  }
}

class PortfolioHome extends StatefulWidget {
  const PortfolioHome({super.key});

  @override
  State<PortfolioHome> createState() => _PortfolioHomeState();
}

class _PortfolioHomeState extends State<PortfolioHome>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _landingKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _experienceKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  late AnimationController _heroController;
  late AnimationController _gridController;
  late AnimationController _pulseController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideIn;
  late Animation<double> _pulse;

  int _activeSection = 0;

  // Color palette — deep navy + cyan tech-noir
  static const Color bgColor = Color(0xFF050D1A);
  static const Color bgSecondary = Color(0xFF080F1F);
  static const Color cyanAccent = Color(0xFF00D4FF);
  static const Color cyanLight = Color(0xFF7EEEFF);
  static const Color cyanDim = Color(0xFF0099BB);
  static const Color textPrimary = Color(0xFFE8F4F8);
  static const Color textSecondary = Color(0xFF6B8FA3);
  static const Color cardBg = Color(0xFF0C1828);
  static const Color borderColor = Color(0xFF1A3040);
  static const Color gridLine = Color(0xFF0A1E2E);

  @override
  void initState() {
    super.initState();

    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _gridController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _heroController, curve: Curves.easeOut),
    );
    _slideIn = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _heroController, curve: Curves.easeOut));

    _pulse = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _heroController.forward();
  }

  @override
  void dispose() {
    _heroController.dispose();
    _gridController.dispose();
    _pulseController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key, int index) {
    setState(() => _activeSection = index);
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 768;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Animated network grid background
          AnimatedBuilder(
            animation: _gridController,
            builder: (context, child) {
              return CustomPaint(
                painter: NetworkGridPainter(_gridController.value),
                size: Size.infinite,
              );
            },
          ),
          // Main scrollable content
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                _buildNavBar(isMobile),
                _buildLandingSection(key: _landingKey, isMobile: isMobile),
                _buildAboutSection(key: _aboutKey, isMobile: isMobile),
                _buildExperienceSection(key: _experienceKey, isMobile: isMobile),
                _buildContactSection(key: _contactKey, isMobile: isMobile),
                _buildFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── NAV BAR ─────────────────────────

  Widget _buildNavBar(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 60,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.92),
        border: const Border(
          bottom: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          Row(
            children: [
              AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) {
                  return Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      border: Border.all(color: cyanAccent.withOpacity(_pulse.value), width: 1.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Center(
                      child: Text(
                        'BS',
                        style: TextStyle(
                          color: cyanAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 14),
              const Text(
                'Bernadeth Soriano',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          if (!isMobile)
            Row(
              children: [
                _navItem('Home', 0, _landingKey),
                _navItem('About', 1, _aboutKey),
                _navItem('Journey', 2, _experienceKey),
                _navItem('Contact', 3, _contactKey),
              ],
            ),
          GestureDetector(
            onTap: () => _scrollToSection(_contactKey, 3),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                border: Border.all(color: cyanAccent),
                borderRadius: BorderRadius.circular(4),
                color: cyanAccent.withOpacity(0.05),
              ),
              child: const Text(
                '> Connect',
                style: TextStyle(
                  color: cyanAccent,
                  fontSize: 13,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(String label, int index, GlobalKey key) {
    final isActive = _activeSection == index;
    return GestureDetector(
      onTap: () => _scrollToSection(key, index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 18),
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? cyanAccent : Colors.transparent,
              width: 1.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? cyanAccent : textSecondary,
            fontSize: 13,
            letterSpacing: 1.2,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // ───────────────────────── LANDING ─────────────────────────

  Widget _buildLandingSection({required GlobalKey key, required bool isMobile}) {
    return Container(
      key: key,
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 100),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 100,
        vertical: isMobile ? 80 : 120,
      ),
      child: FadeTransition(
        opacity: _fadeIn,
        child: SlideTransition(
          position: _slideIn,
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _landingContent(isMobile),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _landingContent(isMobile),
                      ),
                    ),
                    const SizedBox(width: 60),
                    _buildAvatarWidget(),
                  ],
                ),
        ),
      ),
    );
  }

  List<Widget> _landingContent(bool isMobile) {
    return [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: cyanAccent.withOpacity(0.07),
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: cyanAccent.withOpacity(0.25)),
        ),
        child: const Text(
          '// INITIALIZING PORTFOLIO...',
          style: TextStyle(
            color: cyanDim,
            fontSize: 12,
            letterSpacing: 1.5,
          ),
        ),
      ),
      const SizedBox(height: 28),
      Text(
        "Bernadeth\nSoriano",
        style: TextStyle(
          color: textPrimary,
          fontSize: isMobile ? 42 : 68,
          fontWeight: FontWeight.bold,
          height: 1.05,
          letterSpacing: -1,
        ),
      ),
      const SizedBox(height: 14),
      ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          colors: [cyanAccent, cyanLight],
        ).createShader(bounds),
        child: Text(
          'IT Student & Future Network Engineer',
          style: TextStyle(
            color: Colors.white,
            fontSize: isMobile ? 16 : 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      const SizedBox(height: 26),
      Text(
        "I'm a 3rd-year BS Information Technology student at STI-San Jose Del Monte, Bulacan. Passionate about solving problems, learning new technologies, and building toward a career in network engineering.",
        style: TextStyle(
          color: textSecondary,
          fontSize: isMobile ? 14 : 16,
          height: 1.8,
        ),
      ),
      const SizedBox(height: 44),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _buildButton('View Journey', true, () => _scrollToSection(_experienceKey, 2)),
          _buildButton('Contact Me', false, () => _scrollToSection(_contactKey, 3)),
        ],
      ),
      const SizedBox(height: 64),
      _buildStatsRow(isMobile),
    ];
  }

  Widget _buildButton(String label, bool filled, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          color: filled ? cyanAccent.withOpacity(0.12) : Colors.transparent,
          border: Border.all(color: filled ? cyanAccent : borderColor),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: filled ? cyanAccent : textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(bool isMobile) {
    return Wrap(
      spacing: 48,
      runSpacing: 20,
      children: [
        _statItem('BSIT', 'Degree Program'),
        _statItem('3rd Yr', 'Year Level'),
        _statItem('Flutter', 'Self-Learning'),
      ],
    );
  }

  Widget _statItem(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: cyanAccent,
            fontSize: 26,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: textSecondary,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarWidget() {
    return Container(
      width: 320,
      height: 380,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cyanAccent.withOpacity(0.2), width: 1),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cyanAccent.withOpacity(0.07),
            bgSecondary,
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Corner accents
          Positioned(
            top: 0,
            left: 0,
            child: _cornerAccent(true, true),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: _cornerAccent(true, false),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            child: _cornerAccent(false, true),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: _cornerAccent(false, false),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) {
                  return Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: cyanAccent.withOpacity(_pulse.value),
                        width: 2,
                      ),
                      color: cyanAccent.withOpacity(0.08),
                      boxShadow: [
                        BoxShadow(
                          color: cyanAccent.withOpacity(_pulse.value * 0.25),
                          blurRadius: 30,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'BS',
                        style: TextStyle(
                          color: cyanAccent,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 22),
              const Text(
                'Bernadeth Soriano',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'IT Student · STI-SJDM',
                style: TextStyle(color: cyanDim, fontSize: 13, letterSpacing: 0.5),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: ['Java', 'Flutter', 'Python', 'C#'].map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: cyanAccent.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: cyanAccent.withOpacity(0.25)),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(color: cyanLight, fontSize: 11, letterSpacing: 0.5),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cornerAccent(bool top, bool left) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CustomPaint(
        painter: CornerPainter(top: top, left: left),
      ),
    );
  }

  // ───────────────────────── ABOUT ─────────────────────────

  Widget _buildAboutSection({required GlobalKey key, required bool isMobile}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 100,
        vertical: 80,
      ),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('ABOUT ME'),
          const SizedBox(height: 16),
          Text(
            'Who I Am',
            style: TextStyle(
              color: textPrimary,
              fontSize: isMobile ? 32 : 44,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 48),
          isMobile
              ? Column(
                  children: [
                    _aboutText(),
                    const SizedBox(height: 40),
                    _skillsCard(),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _aboutText()),
                    const SizedBox(width: 60),
                    Expanded(flex: 2, child: _skillsCard()),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _aboutText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Hi! I'm Bernadeth Soriano, an Information Technology student from STI-San Jose Del Monte, Bulacan. I'm the programmer of our capstone project and enjoy learning new things in programming every day.",
          style: TextStyle(color: textSecondary, fontSize: 16, height: 1.8),
        ),
        const SizedBox(height: 20),
        const Text(
          "I'm passionate about solving problems and improving my skills. Working on our capstone has given me more experience and confidence. My long-term goal is to become a network engineer.",
          style: TextStyle(color: textSecondary, fontSize: 16, height: 1.8),
        ),
        const SizedBox(height: 32),
        _infoRow(Icons.school_outlined, 'STI - San Jose Del Monte, Bulacan'),
        const SizedBox(height: 12),
        _infoRow(Icons.class_outlined, '3rd Year · BSIT · Enrolled Aug 2024'),
        const SizedBox(height: 12),
        _infoRow(Icons.code_outlined, 'Java · Python · Flutter · C# · MySQL'),
        const SizedBox(height: 12),
        _infoRow(Icons.wifi_outlined, 'Aspiring Network Engineer'),
      ],
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: cyanAccent, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: textPrimary, fontSize: 14, letterSpacing: 0.3),
          ),
        ),
      ],
    );
  }

  Widget _skillsCard() {
    final skills = [
      {'name': 'Java', 'level': 0.65},
      {'name': 'Python', 'level': 0.60},
      {'name': 'HTML & CSS', 'level': 0.60},
      {'name': 'C#', 'level': 0.55},
      {'name': 'MySQL / MongoDB', 'level': 0.55},
      {'name': 'Flutter / Dart', 'level': 0.40},
    ];

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Skills & Technologies',
            style: TextStyle(
              color: textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 28),
          ...skills.map((skill) => _skillBar(
                skill['name'] as String,
                skill['level'] as double,
              )),
        ],
      ),
    );
  }

  Widget _skillBar(String name, double level) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(color: textPrimary, fontSize: 13, letterSpacing: 0.5),
              ),
              Text(
                '${(level * 100).toInt()}%',
                style: const TextStyle(color: cyanAccent, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                height: 4,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: level,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [cyanDim, cyanAccent],
                    ),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                        color: cyanAccent.withOpacity(0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────── EXPERIENCE ─────────────────────────

  Widget _buildExperienceSection({required GlobalKey key, required bool isMobile}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 100,
        vertical: 80,
      ),
      decoration: const BoxDecoration(
        color: bgSecondary,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('EDUCATION & JOURNEY'),
          const SizedBox(height: 16),
          Text(
            'My Path',
            style: TextStyle(
              color: textPrimary,
              fontSize: isMobile ? 32 : 44,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 48),
          _timelineItem(
            title: 'Bachelor of Science in Information Technology',
            subtitle: 'STI - San Jose Del Monte, Bulacan',
            date: 'Aug 2024 - Present',
            description:
                'Currently a 3rd-year BSIT student enrolled since August 2024. Studying core subjects including Java programming, data structures, algorithms, database systems, software engineering, and network fundamentals.',
            isFirst: true,
          ),
          _timelineItem(
            title: 'Capstone Project Developer',
            subtitle: 'Lead Programmer · STI-SJDM',
            date: '2025 - Present',
            description:
                'Serving as the main programmer for our group\'s capstone project. Responsible for system design, development, and implementation — gaining hands-on experience in full project development workflows.',
          ),
          _timelineItem(
            title: 'Flutter / Dart Self-Study',
            subtitle: 'Independent Learning',
            date: '2024 - Present',
            description:
                'Self-learning Flutter and Dart for cross-platform mobile and web development. Actively building projects to reinforce skills and deepen understanding of the framework.',
            isLast: true,
          ),
          const SizedBox(height: 60),
          _sectionLabel('TECH STACK'),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              'Java', 'Python', 'C#', 'Flutter', 'Dart',
              'HTML', 'CSS', 'MySQL', 'MongoDB', 'VS Code',
            ].map((tech) => _techChip(tech)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _timelineItem({
    required String title,
    required String subtitle,
    required String date,
    required String description,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cyanAccent,
                  boxShadow: [
                    BoxShadow(
                      color: cyanAccent.withOpacity(0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    color: borderColor,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 28),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: cyanAccent.withOpacity(0.07),
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: cyanAccent.withOpacity(0.2)),
                        ),
                        child: Text(
                          date,
                          style: const TextStyle(color: cyanLight, fontSize: 11, letterSpacing: 0.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(color: cyanDim, fontSize: 13, letterSpacing: 0.3),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: const TextStyle(
                      color: textSecondary,
                      fontSize: 14,
                      height: 1.7,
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

  Widget _techChip(String tech) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        tech,
        style: const TextStyle(
          color: textPrimary,
          fontSize: 13,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // ───────────────────────── CONTACT ─────────────────────────

  Widget _buildContactSection({required GlobalKey key, required bool isMobile}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 100,
        vertical: 80,
      ),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('CONTACT'),
          const SizedBox(height: 16),
          Text(
            "Let's Connect",
            style: TextStyle(
              color: textPrimary,
              fontSize: isMobile ? 32 : 44,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "I'm open to opportunities, collaborations, and new connections. Feel free to reach out!",
            style: TextStyle(color: textSecondary, fontSize: 16, height: 1.7),
          ),
          const SizedBox(height: 48),
          isMobile
              ? Column(children: [_contactCards()])
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _contactCards()),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _contactCards() {
    return Column(
      children: [
        _contactCard(
          Icons.email_outlined,
          'Email',
          'SorianoBernadeth08@gmail.com',
          'Send me an email anytime!',
        ),
        const SizedBox(height: 16),
        _contactCard(
          Icons.code_outlined,
          'GitHub',
          'github.com/brndth-8',
          'Check out my projects',
        ),
        const SizedBox(height: 16),
        _contactCard(
          Icons.phone_outlined,
          'Mobile',
          '09503732426',
          'Feel free to message or call',
        ),
        const SizedBox(height: 16),
        _contactCard(
          Icons.school_outlined,
          'Education',
          'BS Information Technology',
          'STI - San Jose Del Monte, Bulacan',
        ),
      ],
    );
  }

  Widget _contactCard(IconData icon, String title, String value, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: cyanAccent.withOpacity(0.08),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: cyanAccent.withOpacity(0.2)),
            ),
            child: Icon(icon, color: cyanAccent, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: textSecondary,
                    fontSize: 11,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: cyanDim, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── FOOTER ─────────────────────────

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 28),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text(
            '© 2025 Bernadeth Soriano. All rights reserved.',
            style: TextStyle(color: textSecondary, fontSize: 12, letterSpacing: 0.5),
          ),
          Text(
            'Built with Flutter 💙',
            style: TextStyle(color: textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── SECTION LABEL ─────────────────────────

  Widget _sectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 1,
          color: cyanAccent,
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            color: cyanAccent,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.5,
          ),
        ),
      ],
    );
  }
}

// ─────────────────── PAINTERS ───────────────────

class NetworkGridPainter extends CustomPainter {
  final double animationValue;

  NetworkGridPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF00D4FF).withOpacity(0.025)
      ..strokeWidth = 0.5;

    // Horizontal lines
    for (double y = 0; y < size.height; y += 60) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    // Vertical lines
    for (double x = 0; x < size.width; x += 60) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // Animated data-node dots
    final nodePaint = Paint()
      ..color = const Color(0xFF00D4FF).withOpacity(0.06)
      ..style = PaintingStyle.fill;

    final random = math.Random(99);
    for (int i = 0; i < 20; i++) {
      final cx = random.nextDouble() * size.width;
      final cy = random.nextDouble() * size.height;
      final drift = math.sin((animationValue * 2 * math.pi) + i * 0.8) * 15;
      canvas.drawCircle(Offset(cx, cy + drift), 2, nodePaint);
    }

    // Animated scanning line
    final scanY = (animationValue * size.height * 1.4) % (size.height + 100) - 50;
    final scanPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          const Color(0xFF00D4FF).withOpacity(0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, scanY, size.width, 80))
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, scanY, size.width, 80), scanPaint);
  }

  @override
  bool shouldRepaint(NetworkGridPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue;
}

class CornerPainter extends CustomPainter {
  final bool top;
  final bool left;

  CornerPainter({required this.top, required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00D4FF).withOpacity(0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    final x = left ? 0.0 : size.width;
    final y = top ? 0.0 : size.height;
    final dx = left ? size.width : -size.width;
    final dy = top ? size.height : -size.height;

    path.moveTo(x + dx * 0.5, y);
    path.lineTo(x, y);
    path.lineTo(x, y + dy * 0.5);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CornerPainter oldDelegate) => false;
}
