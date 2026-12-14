import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const BloomApp());
}

const _ink = Color(0xFF20291F);
const _muted = Color(0xFF7C857B);
const _green = Color(0xFF47744F);
const _paleGreen = Color(0xFFE9F0E7);
const _canvas = Color(0xFFF8F8F3);

class BloomApp extends StatelessWidget {
  const BloomApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _green,
      brightness: Brightness.light,
      surface: _canvas,
    );
    return MaterialApp(
      title: 'Bloom',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: _canvas,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: _canvas,
          foregroundColor: _ink,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const BloomHome(),
    );
  }
}

class Habit {
  Habit({
    required this.name,
    required this.category,
    required this.time,
    required this.icon,
    required this.color,
    required this.streak,
    this.isDone = false,
  });

  final String name;
  final String category;
  final String time;
  final IconData icon;
  final Color color;
  final int streak;
  bool isDone;
}

class BloomHome extends StatefulWidget {
  const BloomHome({super.key});

  @override
  State<BloomHome> createState() => _BloomHomeState();
}

class _BloomHomeState extends State<BloomHome> {
  int _selectedTab = 0;
  final List<Habit> _habits = [
    Habit(
      name: 'Drink a glass of water',
      category: 'HEALTH',
      time: '8:00 AM',
      icon: Icons.water_drop_rounded,
      color: const Color(0xFF77A9B7),
      streak: 6,
      isDone: true,
    ),
    Habit(
      name: 'Morning stretch',
      category: 'MOVEMENT',
      time: '8:30 AM',
      icon: Icons.self_improvement_rounded,
      color: const Color(0xFFB88A69),
      streak: 3,
    ),
    Habit(
      name: 'Read for 20 minutes',
      category: 'MIND',
      time: '12:00 PM',
      icon: Icons.menu_book_rounded,
      color: const Color(0xFF8A83B6),
      streak: 12,
    ),
    Habit(
      name: 'Take an evening walk',
      category: 'MOVEMENT',
      time: '6:00 PM',
      icon: Icons.directions_walk_rounded,
      color: const Color(0xFF6D9A73),
      streak: 4,
    ),
  ];

  int get _completedCount => _habits.where((habit) => habit.isDone).length;

  void _toggleHabit(Habit habit) {
    setState(() => habit.isDone = !habit.isDone);
  }

  Future<void> _addHabit() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a habit'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'e.g. Take a short walk',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add habit'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) {
      return;
    }
    setState(() {
      _habits.add(
        Habit(
          name: name,
          category: 'PERSONAL',
          time: 'Anytime',
          icon: Icons.spa_rounded,
          color: _green,
          streak: 0,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _todayPage(),
      _routinesPage(),
      _insightsPage(),
      _profilePage(),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedTab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        backgroundColor: Colors.white,
        indicatorColor: _paleGreen,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_rounded),
            label: 'Insights',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _todayPage() {
    final progress = _habits.isEmpty ? 0.0 : _completedCount / _habits.length;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _topBar(),
              const SizedBox(height: 32),
              Text(
                _greeting(),
                style: const TextStyle(
                  color: _muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'A little better,\nevery day.',
                style: TextStyle(
                  color: _ink,
                  fontSize: 34,
                  height: 1.12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 24),
              _progressCard(progress),
              const SizedBox(height: 28),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Today's habits",
                      style: TextStyle(
                        color: _ink,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addHabit,
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: const Text('Add new'),
                    style: TextButton.styleFrom(foregroundColor: _green),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ..._habits.map((habit) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _habitTile(habit),
                  )),
              const SizedBox(height: 12),
              _encouragementCard(),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _topBar() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _paleGreen,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.spa_rounded, color: _green, size: 24),
        ),
        const SizedBox(width: 10),
        const Text(
          'bloom',
          style: TextStyle(
            color: _ink,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  color: Color(0xFFE39755), size: 18),
              const SizedBox(width: 5),
              Text(
                '${_longestStreak()} day streak',
                style: const TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _longestStreak() {
    if (_habits.isEmpty) {
      return 0;
    }
    return _habits
        .map((habit) => habit.streak)
        .reduce((a, b) => a > b ? a : b);
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'GOOD MORNING, ALEX';
    }
    if (hour < 17) {
      return 'GOOD AFTERNOON, ALEX';
    }
    return 'GOOD EVENING, ALEX';
  }

  Widget _progressCard(double progress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF476F4D),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _green.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _habits.isNotEmpty && _completedCount == _habits.length
                      ? 'You showed up for yourself.'
                      : 'You’re finding your rhythm.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '$_completedCount of ${_habits.length} habits completed today',
                  style: const TextStyle(
                    color: Color(0xFFDCE8D9),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Color(0xFFC9D99E)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          SizedBox(
            width: 66,
            height: 66,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 5,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Color(0xFFC9D99E)),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _habitTile(Habit habit) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: habit.isDone ? const Color(0xFFDDE9DA) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: habit.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(habit.icon, color: habit.color, size: 23),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: TextStyle(
                    color: habit.isDone ? _muted : _ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    decoration:
                        habit.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${habit.category}  ·  ${habit.time}',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: habit.isDone ? 'Mark as not done' : 'Mark as done',
            onPressed: () => _toggleHabit(habit),
            icon: Icon(
              habit.isDone
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: habit.isDone ? _green : const Color(0xFFD2D8CE),
              size: 26,
            ),
          ),
        ],
      ),
    );
  }

  Widget _encouragementCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EEE4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded,
              color: Color(0xFFA58750), size: 21),
          SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A gentle reminder',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Small steps still move you forward. There’s no need to rush.',
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _routinesPage() {
    return _simplePage(
      eyebrow: 'YOUR ROUTINE',
      title: 'Habits that\nfeel like you.',
      child: Column(
        children: [
          _weekStrip(),
          const SizedBox(height: 24),
          for (final habit in _habits)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _habitTile(habit),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _addHabit,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create a new habit'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _green,
                padding: const EdgeInsets.symmetric(vertical: 15),
                side: const BorderSide(color: Color(0xFFD9E2D6)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _weekStrip() {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final today = DateTime.now().weekday - 1;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (index) {
          final isToday = index == today;
          return Column(
            children: [
              Text(days[index],
                  style: const TextStyle(color: _muted, fontSize: 11)),
              const SizedBox(height: 10),
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isToday ? _green : _paleGreen,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isToday ? Icons.circle : Icons.circle_outlined,
                  size: isToday ? 7 : 15,
                  color: isToday ? Colors.white : _muted,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _insightsPage() {
    final completeRatio =
        _habits.isEmpty ? 0.0 : _completedCount / _habits.length;
    return _simplePage(
      eyebrow: 'YOUR PROGRESS',
      title: 'Look how far\nyou’ve come.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('This week',
                    style: TextStyle(color: _muted, fontSize: 13)),
                const SizedBox(height: 8),
                const Text('You’re building something good.',
                    style: TextStyle(
                        color: _ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 23),
                SizedBox(
                  height: 130,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (index) {
                      final values = [
                        0.48,
                        0.72,
                        0.56,
                        0.9,
                        0.67,
                        0.78,
                        completeRatio
                      ];
                      final value = values[index];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 25,
                            height: 98 * value + 8,
                            decoration: BoxDecoration(
                              color: index == 6 ? _green : const Color(0xFFDCE8D9),
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index],
                            style: const TextStyle(color: _muted, fontSize: 10),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  icon: Icons.local_fire_department_rounded,
                  value: '${_longestStreak()}',
                  label: 'Best streak',
                  color: const Color(0xFFD99054),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  icon: Icons.check_circle_outline_rounded,
                  value: '$_completedCount',
                  label: 'Done today',
                  color: _green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Consistency over perfection.',
            style: TextStyle(color: _green, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Every time you come back to a habit, you’re making it a little stronger.',
            style: TextStyle(color: _muted, height: 1.5, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 14),
          Text(value,
              style: const TextStyle(
                  color: _ink, fontSize: 24, fontWeight: FontWeight.w700)),
          Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _profilePage() {
    return _simplePage(
      eyebrow: 'YOUR SPACE',
      title: 'A little space\nto grow.',
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: _paleGreen,
                  child: Text(
                    'A',
                    style: TextStyle(
                        color: _green,
                        fontSize: 27,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                SizedBox(height: 12),
                Text('Alex Morgan',
                    style: TextStyle(
                        color: _ink, fontSize: 18, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Taking it one day at a time',
                    style: TextStyle(color: _muted, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _profileOption(
            Icons.notifications_none_rounded,
            'Reminders',
            'A gentle nudge when you need it',
          ),
          _profileOption(
            Icons.palette_outlined,
            'Appearance',
            'A calm space, just for you',
          ),
          _profileOption(
            Icons.favorite_border_rounded,
            'About Bloom',
            'Growing at your own pace',
          ),
          const SizedBox(height: 16),
          const Text(
            'Your habits are personal. Bloom is here to help you keep them that way.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, height: 1.5, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _profileOption(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: _green, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: _ink, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(subtitle,
                    style: const TextStyle(color: _muted, fontSize: 10)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: _muted, size: 20),
        ],
      ),
    );
  }

  Widget _simplePage({
    required String eyebrow,
    required String title,
    required Widget child,
  }) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _topBar(),
              const SizedBox(height: 34),
              Text(
                eyebrow,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 33,
                  height: 1.12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 24),
              child,
            ]),
          ),
        ),
      ],
    );
  }
}
