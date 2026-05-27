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
      title: 'Kate Colina - Portfolio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE63946),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Georgia',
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
  late AnimationController _particleController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideIn;

  int _activeSection = 0;

  // Colors
  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color redAccent = Color(0xFFE63946);
  static const Color redLight = Color(0xFFFF6B6B);
  static const Color textPrimary = Color(0xFFF1FAEE);
  static const Color textSecondary = Color(0xFFAAAAAA);
  static const Color cardBg = Color(0xFF141414);
  static const Color borderColor = Color(0xFF2A2A2A);

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _heroController, curve: Curves.easeOut),
    );
    _slideIn = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _heroController, curve: Curves.easeOut));

    _heroController.forward();
  }

  @override
  void dispose() {
    _heroController.dispose();
    _particleController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key, int index) {
    setState(() => _activeSection = index);
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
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
          // Animated background
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, child) {
              return CustomPaint(
                painter: ParticlePainter(_particleController.value),
                size: Size.infinite,
              );
            },
          ),
          // Main content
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

  Widget _buildNavBar(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 60,
        vertical: 20,
      ),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.95),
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
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: redAccent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    'K',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Kate Colina',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          if (!isMobile)
            Row(
              children: [
                _navItem('Home', 0, _landingKey),
                _navItem('About', 1, _aboutKey),
                _navItem('Experience', 2, _experienceKey),
                _navItem('Contact', 3, _contactKey),
              ],
            ),
          // CTA button
          GestureDetector(
            onTap: () => _scrollToSection(_contactKey, 3),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: redAccent),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                "Let's Talk",
                style: TextStyle(color: redAccent, fontSize: 14),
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
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? redAccent : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? redAccent : textSecondary,
            fontSize: 14,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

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
          color: redAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: redAccent.withOpacity(0.3)),
        ),
        child: const Text(
          '👋 Hello, World!',
          style: TextStyle(color: redLight, fontSize: 13),
        ),
      ),
      const SizedBox(height: 24),
      Text(
        "I'm Kate Colina",
        style: TextStyle(
          color: textPrimary,
          fontSize: isMobile ? 40 : 64,
          fontWeight: FontWeight.bold,
          height: 1.1,
          letterSpacing: -1,
        ),
      ),
      const SizedBox(height: 12),
      ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          colors: [redAccent, redLight],
        ).createShader(bounds),
        child: Text(
          'IT Student & Java Developer',
          style: TextStyle(
            color: Colors.white,
            fontSize: isMobile ? 22 : 32,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(height: 24),
      Text(
        "I'm a third-year college student who is still learning software development and enjoying the process. I'm excited to keep improving my skills and exploring new technologies as I grow in this field.",
        style: TextStyle(
          color: textSecondary,
          fontSize: isMobile ? 15 : 17,
          height: 1.7,
        ),
      ),
      const SizedBox(height: 40),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _buildButton('View My Work', true, () => _scrollToSection(_experienceKey, 2)),
          _buildButton('Contact Me', false, () => _scrollToSection(_contactKey, 3)),
        ],
      ),
      const SizedBox(height: 60),
      _buildStatsRow(isMobile),
    ];
  }

  Widget _buildButton(String label, bool filled, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          color: filled ? redAccent : Colors.transparent,
          border: Border.all(color: filled ? redAccent : borderColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: filled ? Colors.white : textSecondary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(bool isMobile) {
    return Wrap(
      spacing: 40,
      runSpacing: 20,
      children: [
        _statItem('IT', 'Field of Study'),
        _statItem('Java', 'Primary Language'),
        _statItem('Flutter', 'Frontend Framework'),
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
            color: redAccent,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildAvatarWidget() {
    return Container(
      width: 320,
      height: 380,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: redAccent.withOpacity(0.3), width: 2),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            redAccent.withOpacity(0.15),
            Colors.black.withOpacity(0.5),
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Decorative circles
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: redAccent.withOpacity(0.2), width: 1),
              ),
            ),
          ),
          Positioned(
            bottom: -10,
            left: -10,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: redAccent.withOpacity(0.1),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [redAccent, Color(0xFF9B111E)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: redAccent.withOpacity(0.4),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/profile.png',
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Text(
                          'KC',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Kate Colina',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'IT Student',
                style: TextStyle(color: redLight, fontSize: 14),
              ),
              const SizedBox(height: 20),
              // Skills chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: ['Java', 'Flutter', 'IT'].map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: redAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: redAccent.withOpacity(0.3)),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(color: redLight, fontSize: 12),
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
          "Hi! I'm Kate Colina, an Information Technology student who's still learning software development. I'm currently studying Java, Python, CSS, HTML, and Flutter and I'm proud to say this is my first Flutter build! I enjoy exploring new technologies and creating simple, user-friendly applications.",
          style: TextStyle(color: textSecondary, fontSize: 16, height: 1.8),
        ),
        const SizedBox(height: 20),
        const Text(
          "Outside of coding, I like reading novels to escape from reality, learn new things, and improve my English grammar. They help me relax while also expanding my knowledge and vocabulary.",
          style: TextStyle(color: textSecondary, fontSize: 16, height: 1.8),
        ),
        const SizedBox(height: 32),
        _infoRow(Icons.school_outlined, 'STI - San Jose Del Monte, Bulacan'),
        const SizedBox(height: 12),
        _infoRow(Icons.class_outlined, 'BSIT601 — 3rd Year'),
        const SizedBox(height: 12),
        _infoRow(Icons.code_outlined, 'Java, Python, HTML, CSS, Flutter'),
        const SizedBox(height: 12),
        _infoRow(Icons.calendar_today_outlined, 'Started: August 23, 2023 — Present'),
      ],
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: redAccent, size: 18),
        const SizedBox(width: 12),
        Text(text, style: const TextStyle(color: textPrimary, fontSize: 15)),
      ],
    );
  }

  Widget _skillsCard() {
    final skills = [
      {'name': 'Java Programming', 'level': 0.60},
      {'name': 'HTML & CSS', 'level': 0.60},
      {'name': 'Python', 'level': 0.30},
      {'name': 'Flutter / Dart', 'level': 0.50},
    ];

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Skills & Technologies',
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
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
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: const TextStyle(color: textPrimary, fontSize: 14)),
              Text(
                '${(level * 100).toInt()}%',
                style: const TextStyle(color: redAccent, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                height: 6,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              FractionallySizedBox(
                widthFactor: level,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [redAccent, redLight],
                    ),
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: [
                      BoxShadow(
                        color: redAccent.withOpacity(0.4),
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

  Widget _buildExperienceSection({required GlobalKey key, required bool isMobile}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 100,
        vertical: 80,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D0D),
        border: const Border(top: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('EXPERIENCE & EDUCATION'),
          const SizedBox(height: 16),
          Text(
            'My Journey',
            style: TextStyle(
              color: textPrimary,
              fontSize: isMobile ? 32 : 44,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 48),
          // Education Timeline
          _timelineItem(
            title: 'Bachelor of Science in Information Technology',
            subtitle: 'STI - San Jose Del Monte, Bulacan',
            date: 'Aug 2023 - Present',
            description:
                'Currently a 3rd year BSIT student (Section: BSIT601) at STI San Jose Del Monte, Bulacan. Studying core subjects including Java programming, data structures, algorithms, and database systems.',
            isFirst: true,
          ),
          _timelineItem(
            title: 'Java Fundamentals Award',
            subtitle: 'Computer Programming 2 — Academic Achievement',
            date: 'Sep 5, 2025',
            description:
                'Awarded for Java Fundamentals in Computer Programming 2. Recognized for demonstrating strong understanding of object-oriented programming concepts using Java.',
          ),
          _timelineItem(
            title: 'Flutter Development',
            subtitle: 'Self-Learning',
            date: '2026',
            description:
                'Started learning Flutter framework for cross-platform app development. This portfolio is my first Flutter build — proud to have built it from scratch!',
            isLast: true,
          ),
          const SizedBox(height: 60),
          // Tech stack
          _sectionLabel('TECH STACK'),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              'Java', 'Python', 'Flutter', 'Dart', 'HTML', 'CSS',
              'VS Code', 'OOP', 'STI SJDM',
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
          // Timeline line
          Column(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: redAccent,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: borderColor,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 32),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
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
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: redAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: redAccent.withOpacity(0.3)),
                        ),
                        child: Text(
                          date,
                          style: const TextStyle(
                              color: redLight, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style:
                        const TextStyle(color: redAccent, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: const TextStyle(
                        color: textSecondary, fontSize: 14, height: 1.7),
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
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        tech,
        style: const TextStyle(color: textPrimary, fontSize: 14),
      ),
    );
  }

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
              ? Column(
                  children: [
                    _contactCards(),
                  ],
                )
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
          'kategetutuacolina02@gmail.com',
          'Send me an email anytime!',
        ),
        const SizedBox(height: 16),
        _contactCard(
          Icons.school_outlined,
          'Education',
          'BS Information Technology',
          'Currently enrolled student',
        ),
        const SizedBox(height: 16),
        _contactCard(
          Icons.code_outlined,
          'GitHub',
          'github.com/katecolina',
          'Check out my projects',
        ),
      ],
    );
  }

  Widget _contactCard(
      IconData icon, String title, String value, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: redAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: redAccent, size: 22),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(color: textSecondary, fontSize: 12)),
              Text(value,
                  style: const TextStyle(
                      color: textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              Text(subtitle,
                  style: const TextStyle(color: redLight, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contactForm() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Send a Message',
            style: TextStyle(
                color: textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _inputField('Your Name', Icons.person_outline),
          const SizedBox(height: 16),
          _inputField('Your Email', Icons.email_outlined),
          const SizedBox(height: 16),
          _inputField('Message', Icons.message_outlined, maxLines: 4),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [redAccent, Color(0xFFFF6B6B)],
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: redAccent.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'Send Message',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField(String hint, IconData icon, {int maxLines = 1}) {
    return TextField(
      maxLines: maxLines,
      style: const TextStyle(color: textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: textSecondary, fontSize: 14),
        prefixIcon: maxLines == 1 ? Icon(icon, color: textSecondary, size: 18) : null,
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: redAccent),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 30),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '© 2025 Kate Colina. All rights reserved.',
            style: TextStyle(color: textSecondary, fontSize: 13),
          ),
          const Text(
            'Built with Flutter 💙',
            style: TextStyle(color: textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 2,
          color: redAccent,
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            color: redAccent,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

// Particle background painter
class ParticlePainter extends CustomPainter {
  final double animationValue;

  ParticlePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE63946).withOpacity(0.04)
      ..style = PaintingStyle.fill;

    final random = math.Random(42);
    for (int i = 0; i < 30; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 3 + 1;
      final offset = math.sin((animationValue * 2 * math.pi) + i) * 20;

      canvas.drawCircle(Offset(x, y + offset), radius, paint);
    }

    // Draw subtle grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFFE63946).withOpacity(0.02)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 80) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 80) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) =>
      oldDelegate.animationValue != animationValue;
}