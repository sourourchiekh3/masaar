// lib/services/client_main_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ✅ bon import
import 'package:video_player/video_player.dart';
import '../core/app_colors.dart';
import '../data/dashboard_service.dart';
import 'client_dashboard_page.dart';

class ClientMainPage extends StatefulWidget {
  const ClientMainPage({super.key});

  @override
  State<ClientMainPage> createState() => _ClientMainPageState();
}

class _ClientMainPageState extends State<ClientMainPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
       ClientDashboardPage( onTapWorkout: () {
         setState(() => _index = 1); // -> onglet Workout
       },),
      const WorkoutTabPage(),
      const DietPlanPage(),
      const ProfileTabPage(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        color: AppColors.background,
        child: pages[_index],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textLight.withOpacity(0.7),
          showUnselectedLabels: true,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.fitness_center),
              label: 'Workout',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.restaurant),
              label: 'Diet',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// ============= WORKOUT TAB (uses /me/workout-plan) =============

class WorkoutTabPage extends StatefulWidget {
  const WorkoutTabPage({super.key});

  @override
  State<WorkoutTabPage> createState() => _WorkoutTabPageState();
}

class _WorkoutTabPageState extends State<WorkoutTabPage> {
  late Future<WorkoutPlanDto?> _future;

  @override
  void initState() {
    super.initState();
    _future = DashboardService.I.getTodayWorkoutPlan();
  }

  Future<void> _reload() async {
    setState(() {
      _future = DashboardService.I.getTodayWorkoutPlan();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<WorkoutPlanDto?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting &&
            !snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Error while loading workout plan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('${snap.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _reload,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final plan = snap.data;
        if (plan == null || plan.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: const [
                Text(
                  'Your coach has not assigned a workout for today yet.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (plan.header != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.header!.title ?? 'Workout plan',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Day ${plan.header!.dayNumber}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        if (plan.header!.coachName != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Coach: ${plan.header!.coachName}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              for (final ex in plan.items) _WorkoutExerciseCard(ex: ex),
            ],
          ),
        );
      },
    );
  }
}

// --------- CARD AVEC CHRONOMÈTRE + SAUVEGARDE ---------

class _WorkoutExerciseCard extends StatefulWidget {
  final WorkoutExerciseDto ex;
  const _WorkoutExerciseCard({required this.ex});

  @override
  State<_WorkoutExerciseCard> createState() => _WorkoutExerciseCardState();
}

class _WorkoutExerciseCardState extends State<_WorkoutExerciseCard> {
  Timer? _timer;
  bool _running = false;
  bool _done = false;
  late int _remaining; // secondes

  String get _storeKey => 'workout_${widget.ex.workoutId}';

  @override
  void initState() {
    super.initState();
    _remaining = widget.ex.durationSec > 0 ? widget.ex.durationSec : 30;
    _loadState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _saveState();
    super.dispose();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final r = prefs.getInt('${_storeKey}_remaining');
    final d = prefs.getBool('${_storeKey}_done');

    if (!mounted) return;
    setState(() {
      if (r != null && r > 0) _remaining = r;
      if (d != null) _done = d;
      _running = false; // on revient toujours en pause
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('${_storeKey}_remaining', _remaining);
    await prefs.setBool('${_storeKey}_done', _done);
  }

  String _format(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _toggleTimer() {
    if (_done) return;

    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      _saveState();
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_remaining <= 1) {
          t.cancel();
          setState(() {
            _remaining = 0;
            _running = false;
            _done = true;
          });
          _saveState();
          _onFinished();
        } else {
          setState(() => _remaining--);
          _saveState();
        }
      });

      setState(() => _running = true);
    }
  }

  Future<void> _onFinished() async {
    try {
      await DashboardService.I.logWorkout(
        workoutId: widget.ex.workoutId,
        durationSec: widget.ex.durationSec,
        completed: true,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout step completed ✅')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error while logging workout')),
      );
    }
  }
  void _openVideo() {
    final ex = widget.ex;
    if (ex.videoUrl == null || ex.videoUrl!.isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutVideoPage(
          url: ex.videoUrl!,
          title: ex.title,
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final ex = widget.ex;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            GestureDetector(
              onTap: _openVideo,
              child: Stack(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.shade200,
                      image: ex.imageUrl != null
                          ? DecorationImage(
                        image: NetworkImage(ex.imageUrl!),
                        fit: BoxFit.cover,
                      )
                          : null,
                    ),
                    child: ex.imageUrl == null
                        ? const Icon(Icons.fitness_center)
                        : null,
                  ),
                  if (ex.videoUrl != null && ex.videoUrl!.isNotEmpty)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.black26,
                        ),
                        child: const Icon(
                          Icons.play_circle_fill,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ex.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _format(_remaining),
                    style: TextStyle(
                      fontSize: 14,
                      color: _done
                          ? Colors.green
                          : (_running ? Colors.orange : Colors.grey),
                      fontWeight:
                      _running || _done ? FontWeight.bold : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              iconSize: 30,
              color: _done
                  ? Colors.green
                  : (_running ? Colors.orange : Colors.blueGrey),
              onPressed: _toggleTimer,
              icon: Icon(
                _done
                    ? Icons.check_circle
                    : (_running ? Icons.pause_circle : Icons.play_circle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============= DIET TAB (uses /me/diet-plan) =============

class DietPlanPage extends StatefulWidget {
  const DietPlanPage({super.key});

  @override
  State<DietPlanPage> createState() => _DietPlanPageState();
}

class _DietPlanPageState extends State<DietPlanPage> {
  late Future<DietPlanDto?> _future;

  @override
  void initState() {
    super.initState();
    _future = DashboardService.I.getTodayDietPlan();
  }

  Future<void> _reload() async {
    setState(() {
      _future = DashboardService.I.getTodayDietPlan();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DietPlanDto?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting &&
            !snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Error while loading diet plan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('${snap.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _reload,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final plan = snap.data;
        if (plan == null || plan.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: const [
                Text(
                  'Your coach has not assigned a diet for today yet.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (plan.header != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.header!.title ?? 'Diet plan',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Day ${plan.header!.dayNumber}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        if (plan.header!.coachName != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Coach: ${plan.header!.coachName}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              for (final m in plan.items) _DietMealCard(meal: m),
            ],
          ),
        );
      },
    );
  }
}

class _DietMealCard extends StatelessWidget {
  final DietMealDto meal;
  const _DietMealCard({required this.meal});

  @override
  Widget build(BuildContext context) {
    final macros = [
      if (meal.calories != null) '${meal.calories} kcal',
      if (meal.protein != null) 'P ${meal.protein!.toStringAsFixed(0)}g',
      if (meal.carbs != null) 'C ${meal.carbs!.toStringAsFixed(0)}g',
      if (meal.fat != null) 'F ${meal.fat!.toStringAsFixed(0)}g',
    ].join('   ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey.shade200,
                image: meal.imageUrl != null
                    ? DecorationImage(
                  image: NetworkImage(meal.imageUrl!),
                  fit: BoxFit.cover,
                )
                    : null,
              ),
              child:
              meal.imageUrl == null ? const Icon(Icons.restaurant) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (macros.isNotEmpty)
                    Text(
                      macros,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============= PROFILE TAB (simple + bouton WhatsApp) =============

class ProfileTabPage extends StatelessWidget {
  const ProfileTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Profile and WhatsApp chat placeholder'),
    );
  }
}
class WorkoutVideoPage extends StatefulWidget {
  final String url;
  final String title;

  const WorkoutVideoPage({
    super.key,
    required this.url,
    required this.title,
  });

  @override
  State<WorkoutVideoPage> createState() => _WorkoutVideoPageState();
}

class _WorkoutVideoPageState extends State<WorkoutVideoPage> {

  late VideoPlayerController _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _ready = true);
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      backgroundColor: Colors.black,
      body: Center(
        child: _ready
            ? AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: VideoPlayer(_controller),
        )
            : const CircularProgressIndicator(),
      ),
      floatingActionButton: _ready
          ? FloatingActionButton(
        onPressed: () {
          setState(() {
            _controller.value.isPlaying
                ? _controller.pause()
                : _controller.play();
          });
        },
        child: Icon(
          _controller.value.isPlaying
              ? Icons.pause
              : Icons.play_arrow,
        ),
      )
          : null,
    );
  }
}

