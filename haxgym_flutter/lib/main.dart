import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const HaxGymApp());
}

class Exercise {
  final String id;
  final String name;
  final String primary;
  final String secondary;
  final String equip;
  final String pose;
  final List<String> steps;

  const Exercise({
    required this.id,
    required this.name,
    required this.primary,
    required this.secondary,
    required this.equip,
    required this.pose,
    required this.steps,
  });
}

const List<Exercise> kExercises = [
  Exercise(id: 'db_bench', name: 'Dumbbell Bench Press', primary: 'Chest', secondary: 'Triceps', equip: 'Dumbbell', pose: 'bench', steps: ['Lie flat on a bench with your feet flat on the ground and your back pressed against the pad.', 'Press dumbbells straight up over your chest until arms are extended.', 'Lower slowly with elbows at 45° and repeat.']),
  Exercise(id: 'chest_dip', name: 'Chest Dip', primary: 'Chest', secondary: 'Triceps', equip: 'Bodyweight', pose: 'dip', steps: ['Position yourself on parallel bars with your arms fully extended and your body leaning slightly forward.', 'Lower your torso until elbows reach 90°.', 'Press back up strongly to lockout.']),
  Exercise(id: 'pushup', name: 'Regular Push-ups', primary: 'Chest', secondary: 'Shoulders', equip: 'Bodyweight', pose: 'pushup', steps: ['Place hands shoulder-width apart in a straight plank.', 'Lower chest toward the floor under control.', 'Drive through palms to full extension.']),
  Exercise(id: 'bb_bench', name: 'Barbell Bench Press', primary: 'Chest', secondary: 'Triceps', equip: 'Barbell', pose: 'bench', steps: ['Retract shoulder blades into the bench.', 'Lower barbell to mid-chest.', 'Press explosively straight up.']),
  Exercise(id: 'pullup', name: 'Pull-ups', primary: 'Back', secondary: 'Biceps', equip: 'Bodyweight', pose: 'pullup', steps: ['Grip bar slightly wider than shoulders.', 'Drive elbows down to pull chest toward bar.', 'Lower smoothly with full control.']),
  Exercise(id: 'lat_pulldown', name: 'Lat Pulldown', primary: 'Back', secondary: 'Biceps', equip: 'Cable / Machine', pose: 'pullup', steps: ['Sit tall and grip bar wide.', 'Pull bar down to upper chest squeezing lats.', 'Return slowly to full stretch.']),
  Exercise(id: 'bb_row', name: 'Barbell Bent-Over Row', primary: 'Back', secondary: 'Forearms', equip: 'Barbell', pose: 'row', steps: ['Hinge at hips with a flat back.', 'Pull barbell toward lower ribs.', 'Lower under control.']),
  Exercise(id: 'db_row', name: 'Dumbbell Single-Arm Row', primary: 'Back', secondary: 'Biceps', equip: 'Dumbbell', pose: 'row', steps: ['Support one hand on bench, keep back flat.', 'Pull dumbbell toward hip.', 'Control the descent.']),
  Exercise(id: 'ohp_bb', name: 'Barbell Overhead Press', primary: 'Shoulders', secondary: 'Triceps', equip: 'Barbell', pose: 'ohp', steps: ['Brace core and glutes tightly.', 'Press barbell straight overhead.', 'Lower to upper chest under control.']),
  Exercise(id: 'db_ohp', name: 'Dumbbell Shoulder Press', primary: 'Shoulders', secondary: 'Triceps', equip: 'Dumbbell', pose: 'ohp', steps: ['Start dumbbells at ear level.', 'Press overhead without arching lower back.']),
  Exercise(id: 'lat_raise', name: 'Dumbbell Lateral Raise', primary: 'Shoulders', secondary: 'Traps', equip: 'Dumbbell', pose: 'ohp', steps: ['Raise dumbbells out to sides to shoulder height.', 'Lead with elbows and lower slowly.']),
  Exercise(id: 'db_curl', name: 'Dumbbell Bicep Curl', primary: 'Biceps', secondary: 'Forearms', equip: 'Dumbbell', pose: 'curl', steps: ['Keep elbows pinned to your sides.', 'Curl dumbbells up and squeeze biceps.', 'Lower slowly.']),
  Exercise(id: 'bb_curl', name: 'Barbell Bicep Curl', primary: 'Biceps', secondary: 'Forearms', equip: 'Barbell', pose: 'curl', steps: ['Hold barbell shoulder-width underhand.', 'Curl up without swinging torso.']),
  Exercise(id: 'diamond_pushup', name: 'Diamond Push-ups', primary: 'Triceps', secondary: 'Chest', equip: 'Bodyweight', pose: 'pushup', steps: ['Form a diamond with thumbs and index fingers.', 'Lower chest to hands and press up.']),
  Exercise(id: 'plank', name: 'Forearm Plank', primary: 'Abs', secondary: 'Shoulders', equip: 'Bodyweight', pose: 'pushup', steps: ['Rest on forearms with straight body line.', 'Brace abs and glutes tightly.']),
  Exercise(id: 'kb_twist', name: 'Kettlebell Russian Twist', primary: 'Abs', secondary: 'Forearms', equip: 'Kettlebell', pose: 'squat', steps: ['Lean back 45° holding kettlebell.', 'Rotate torso smoothly side to side.']),
  Exercise(id: 'bb_squat', name: 'Barbell Back Squat', primary: 'Quads', secondary: 'Glutes', equip: 'Barbell', pose: 'squat', steps: ['Rest bar on upper traps, brace core.', 'Squat down until thighs are parallel.', 'Drive through heels to stand.']),
  Exercise(id: 'bw_squat', name: 'Bodyweight Squats', primary: 'Quads', secondary: 'Glutes', equip: 'Bodyweight', pose: 'squat', steps: ['Feet shoulder-width apart.', 'Sit hips back and down, keep chest tall.']),
  Exercise(id: 'bb_deadlift', name: 'Barbell Deadlift', primary: 'Hamstrings', secondary: 'Glutes', equip: 'Barbell', pose: 'row', steps: ['Stand with bar over mid-foot, flat back.', 'Drive floor away and lock hips at top.']),
  Exercise(id: 'kb_swing', name: 'Kettlebell Swing', primary: 'Glutes', secondary: 'Hamstrings', equip: 'Kettlebell', pose: 'row', steps: ['Hinge hips back and snap glutes forward to swing kettlebell to chest height.']),
  Exercise(id: 'band_row', name: 'Resistance Band Row', primary: 'Back', secondary: 'Biceps', equip: 'Resistance Band', pose: 'row', steps: ['Anchor band at chest height and pull elbows back.']),
  Exercise(id: 'calf_raise', name: 'Standing Calf Raise', primary: 'Calves', secondary: 'Quads', equip: 'Bodyweight', pose: 'squat', steps: ['Rise onto toes with full pause at top.', 'Lower heels slowly for a deep stretch.']),
];

const List<String> kEquipList = ['Bodyweight', 'Dumbbell', 'Barbell', 'Kettlebell', 'Resistance Band', 'Cable / Machine'];
const List<String> kMuscleList = ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps', 'Abs', 'Quads', 'Hamstrings', 'Glutes', 'Calves'];

class HaxGymApp extends StatefulWidget {
  const HaxGymApp({super.key});
  @override
  State<HaxGymApp> createState() => _HaxGymAppState();
}

class _HaxGymAppState extends State<HaxGymApp> {
  Color _accent = const Color(0xFF3B82F6);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HaxGym',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0C),
        colorScheme: ColorScheme.dark(primary: _accent, secondary: const Color(0xFF06B6D4), surface: const Color(0xFF141519)),
      ),
      home: HaxGymShell(accent: _accent, onAccentChanged: (c) => setState(() => _accent = c)),
    );
  }
}

class HaxGymShell extends StatefulWidget {
  final Color accent;
  final ValueChanged<Color> onAccentChanged;
  const HaxGymShell({super.key, required this.accent, required this.onAccentChanged});

  @override
  State<HaxGymShell> createState() => _HaxGymShellState();
}

class _HaxGymShellState extends State<HaxGymShell> {
  int _navIdx = 0; // 0: Workouts (3-Step Wizard), 1: Programs, 2: Statistics, 3: Tools
  int _wizardStep = 1; // 1: Equipment, 2: Muscles, 3: Exercises
  final Set<String> _selectedEquips = {'Bodyweight', 'Dumbbell'};
  final Set<String> _selectedMuscles = {'Chest'};
  final List<Exercise> _routine = [];
  Map<String, List<Map<String, dynamic>>> _logsByDate = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('haxgym_v2_logs');
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _logsByDate = decoded.map((k, v) => MapEntry(k, List<Map<String, dynamic>>.from(v as List)));
    }
    setState(() => _loaded = true);
  }

  Future<void> _saveLog(Exercise ex, double weight, int reps, int rpe) async {
    final day = DateTime.now().toIso8601String().split('T').first;
    final list = List<Map<String, dynamic>>.from(_logsByDate[day] ?? []);
    list.add({'id': ex.id, 'name': ex.name, 'muscle': ex.primary, 'weight': weight, 'reps': reps, 'rpe': rpe});
    setState(() => _logsByDate[day] = list);
    final p = await SharedPreferences.getInstance();
    await p.setString('haxgym_v2_logs', jsonEncode(_logsByDate));
  }

  void _openExerciseDetail(Exercise ex) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ExerciseDetailScreen(
        exercise: ex,
        accent: widget.accent,
        inRoutine: _routine.any((r) => r.id == ex.id),
        onToggleRoutine: () {
          setState(() {
            if (_routine.any((r) => r.id == ex.id)) {
              _routine.removeWhere((r) => r.id == ex.id);
            } else {
              _routine.add(ex);
            }
          });
        },
        onLogSet: (w, r, rpe) => _saveLog(ex, w, r, rpe),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _navIdx == 0
          ? AppBar(
              backgroundColor: const Color(0xFF0A0A0C),
              title: Row(
                children: [
                  Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(color: widget.accent, borderRadius: BorderRadius.circular(8)),
                    alignment: Alignment.center,
                    child: const Text('HG', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.white)),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('HaxGym Builder', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      Text('Offline • Developed by Haxxel', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
              actions: [
                IconButton(icon: const Icon(Icons.palette_outlined), onPressed: () => _showThemePicker(context)),
              ],
            )
          : null,
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _navIdx,
              children: [
                _buildWizardTab(),
                _buildProgramsTab(),
                _buildStatsTab(),
                _buildToolsTab(),
              ],
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIdx,
        onTap: (i) => setState(() => _navIdx = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF101114),
        selectedItemColor: const Color(0xFF38BDF8),
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Workouts'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Programs'),
          BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: 'Statistics'),
          BottomNavigationBarItem(icon: Icon(Icons.build_outlined), label: 'Tools'),
        ],
      ),
    );
  }

  Widget _buildWizardTab() {
    final matched = kExercises.where((e) {
      final eqOk = _selectedEquips.isEmpty || _selectedEquips.contains(e.equip);
      final muOk = _selectedMuscles.isEmpty || _selectedMuscles.contains(e.primary);
      return eqOk && muOk;
    }).toList();

    return Column(
      children: [
        // 3-Step Vertical Stepper Header (matching workout.cool reference)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              _stepRow(1, 'Equipment', 'Select your equipment'),
              _stepRow(2, 'Muscles', 'Choose your training'),
              _stepRow(3, 'Exercises', 'Customize your workout (${matched.length})'),
            ],
          ),
        ),
        const Divider(height: 1, color: Colors.white12),
        Expanded(
          child: _wizardStep == 1
              ? _buildEquipGrid()
              : _wizardStep == 2
                  ? _buildMuscleMapStep()
                  : _buildExerciseStep(matched),
        ),
        // Bottom Previous / Continue Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(color: Color(0xFF121318), border: Border(top: BorderSide(color: Colors.white12))),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _wizardStep > 1 ? () => setState(() => _wizardStep--) : null,
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder(), side: const BorderSide(color: Colors.white24), padding: const EdgeInsets.symmetric(vertical: 13)),
                  child: const Text('← Previous'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _wizardStep < 3 ? () => setState(() => _wizardStep++) : null,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white, shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(vertical: 13)),
                  child: Text(_wizardStep < 3 ? 'Continue →' : '${matched.length} Ready'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stepRow(int num, String title, String sub) {
    final active = _wizardStep == num;
    final done = _wizardStep > num;
    return InkWell(
      onTap: () => setState(() => _wizardStep = num),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: active ? widget.accent : (done ? const Color(0xFF10B981) : const Color(0xFF1F2937)),
              child: Text('$num', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: active ? const Color(0xFF60A5FA) : Colors.white70)),
                Text(sub, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEquipGrid() {
    final icons = {
      'Bodyweight': Icons.accessibility_new_rounded,
      'Dumbbell': Icons.fitness_center,
      'Barbell': Icons.linear_scale,
      'Kettlebell': Icons.sports_mma,
      'Resistance Band': Icons.waves,
      'Cable / Machine': Icons.settings_input_component,
    };
    return GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(14),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.05,
      children: kEquipList.map((eq) {
        final sel = _selectedEquips.contains(eq);
        return GestureDetector(
          onTap: () => setState(() => sel ? _selectedEquips.remove(eq) : _selectedEquips.add(eq)),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF161B26),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: sel ? widget.accent : Colors.white12, width: sel ? 2 : 1),
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Icon(sel ? Icons.check_circle : Icons.circle, size: 16, color: sel ? widget.accent : Colors.white24),
                ),
                Icon(icons[eq] ?? Icons.fitness_center, size: 46, color: sel ? const Color(0xFFFACC15) : const Color(0xFFCBD5E1)),
                Text(eq, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMuscleMapStep() {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Text('Select the muscle(s) you want to train by clicking on them.', textAlign: TextAlign.center, style: TextStyle(fontStyle: FontStyle.italic, color: Colors.white70, fontSize: 13)),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, c) => GestureDetector(
              onTapUp: (d) => _tapAnatomicalMap(d.localPosition, Size(c.maxWidth, c.maxHeight)),
              child: CustomPaint(
                size: Size(c.maxWidth, c.maxHeight),
                painter: AnatomicalBodyPainter(selected: _selectedMuscles, highlight: widget.accent),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: kMuscleList.map((m) {
              final sel = _selectedMuscles.contains(m);
              return FilterChip(
                label: Text(m, style: const TextStyle(fontSize: 11)),
                selected: sel,
                onSelected: (_) => setState(() => sel ? _selectedMuscles.remove(m) : _selectedMuscles.add(m)),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _tapAnatomicalMap(Offset p, Size s) {
    final x = p.dx / s.width;
    final y = p.dy / s.height;
    String hit = 'Chest';
    if (x <= 0.5) {
      if (y < 0.28) hit = 'Shoulders';
      else if (y < 0.38) hit = 'Chest';
      else if (y < 0.52) hit = (x < 0.19 || x > 0.31) ? 'Biceps' : 'Abs';
      else if (y < 0.76) hit = 'Quads';
      else hit = 'Calves';
    } else {
      if (y < 0.28) hit = 'Shoulders';
      else if (y < 0.45) hit = (x < 0.69 || x > 0.81) ? 'Triceps' : 'Back';
      else if (y < 0.60) hit = 'Glutes';
      else if (y < 0.78) hit = 'Hamstrings';
      else hit = 'Calves';
    }
    setState(() => _selectedMuscles.contains(hit) ? _selectedMuscles.remove(hit) : _selectedMuscles.add(hit));
  }

  Widget _buildExerciseStep(List<Exercise> list) {
    if (list.isEmpty) {
      return const Center(child: Text('No exercises match. Tap Previous to add equipment/muscles.', style: TextStyle(color: Colors.grey)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final ex = list[i];
        return InkWell(
          onTap: () => _openExerciseDetail(ex),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF141519), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
            child: Row(
              children: [
                Container(
                  width: 58, height: 58,
                  decoration: BoxDecoration(color: const Color(0xFF1B1C22), borderRadius: BorderRadius.circular(12)),
                  child: CustomPaint(painter: WhiteLineExercisePainter(pose: ex.pose, t: 0.35)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ex.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text('${ex.primary} • ${ex.secondary} • ${ex.equip}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white54),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgramsTab() {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('My Active Routine', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          if (_routine.isEmpty)
            const Text('Tap any exercise and press "Add to routine (+)" to build your workout.', style: TextStyle(color: Colors.grey))
          else
            ..._routine.map((ex) => ListTile(
              title: Text(ex.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${ex.primary} • ${ex.equip}'),
              trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => setState(() => _routine.removeWhere((r) => r.id == ex.id))),
              onTap: () => _openExerciseDetail(ex),
            )),
        ],
      ),
    );
  }

  Widget _buildStatsTab() {
    final today = DateTime.now().toIso8601String().split('T').first;
    final logs = _logsByDate[today] ?? [];
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Today’s Logged Sets', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          if (logs.isEmpty) const Text('No sets logged today yet.', style: TextStyle(color: Colors.grey)),
          ...logs.map((l) => Card(
            color: const Color(0xFF141519),
            child: ListTile(
              title: Text('${l['name']}', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${l['weight']} kg × ${l['reps']} reps • RPE ${l['rpe']}'),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildToolsTab() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('HaxGym Tools & Themes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            ElevatedButton.icon(onPressed: () => _showThemePicker(context), icon: const Icon(Icons.palette), label: const Text('Customize Accent Theme')),
            const SizedBox(height: 12),
            const Text('All 22 offline exercises, interactive body map, and set logs are stored 100% locally on your phone.', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _showThemePicker(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 10,
          children: [
            ElevatedButton(onPressed: () { widget.onAccentChanged(const Color(0xFF3B82F6)); Navigator.pop(ctx); }, child: const Text('Cobalt Blue')),
            ElevatedButton(onPressed: () { widget.onAccentChanged(const Color(0xFF10B981)); Navigator.pop(ctx); }, child: const Text('Cyber Emerald')),
            ElevatedButton(onPressed: () { widget.onAccentChanged(const Color(0xFFE11D48)); Navigator.pop(ctx); }, child: const Text('Crimson Forge')),
            ElevatedButton(onPressed: () { widget.onAccentChanged(const Color(0xFF8B5CF6)); Navigator.pop(ctx); }, child: const Text('Royal Purple')),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// GYMMANE-STYLE EXERCISE DETAIL SCREEN (Matches 1000620179.jpg & 1000620180.jpg)
// ============================================================================
class ExerciseDetailScreen extends StatefulWidget {
  final Exercise exercise;
  final Color accent;
  final bool inRoutine;
  final VoidCallback onToggleRoutine;
  final void Function(double weight, int reps, int rpe) onLogSet;

  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
    required this.accent,
    required this.inRoutine,
    required this.onToggleRoutine,
    required this.onLogSet,
  });

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late bool _inRoutine;
  int _restSeconds = 90;
  Timer? _restTimer;
  int _restRemaining = 0;
  final _wCtrl = TextEditingController(text: '20');
  final _rCtrl = TextEditingController(text: '10');

  @override
  void initState() {
    super.initState();
    _inRoutine = widget.inRoutine;
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _restTimer?.cancel();
    _wCtrl.dispose();
    _rCtrl.dispose();
    super.dispose();
  }

  void _startRestTimer() {
    _restTimer?.cancel();
    setState(() => _restRemaining = _restSeconds);
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_restRemaining <= 1) {
        t.cancel();
        HapticFeedback.heavyImpact();
        setState(() => _restRemaining = 0);
      } else {
        setState(() => _restRemaining--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        leading: IconButton(icon: const Icon(Icons.chevron_left, size: 28), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(icon: Icon(_inRoutine ? Icons.star : Icons.star_border, color: _inRoutine ? Colors.amber : Colors.white70), onPressed: () {
            widget.onToggleRoutine();
            setState(() => _inRoutine = !_inRoutine);
          }),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
        children: [
          // White-Line Anatomical Exercise Illustration Card (GymMane Style)
          Container(
            height: 220,
            decoration: BoxDecoration(color: const Color(0xFF18181B), borderRadius: BorderRadius.circular(20)),
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => CustomPaint(painter: WhiteLineExercisePainter(pose: ex.pose, t: _ctrl.value)),
            ),
          ),
          const SizedBox(height: 18),
          Text(ex.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 14),

          // PRIMARY | SECONDARY | EQUIPMENT Row
          Row(
            children: [
              Expanded(child: _metaCol('PRIMARY', ex.primary)),
              Expanded(child: _metaCol('SECONDARY', ex.secondary)),
              Expanded(child: _metaCol('EQUIPMENT', ex.equip)),
            ],
          ),
          const SizedBox(height: 18),

          // Add to routine card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(color: const Color(0xFF141417), borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                const Icon(Icons.playlist_add, color: Colors.white70),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_inRoutine ? 'Added to routine' : 'Add to routine', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      Text(_inRoutine ? 'Saved in Programs tab' : 'Not in any routine yet', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: Icon(_inRoutine ? Icons.check : Icons.add, color: Colors.black),
                    onPressed: () {
                      widget.onToggleRoutine();
                      setState(() => _inRoutine = !_inRoutine);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Settings for this exercise (Rest Timer | Progression)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF141417), borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tune, size: 18, color: Colors.white70),
                    SizedBox(width: 10),
                    Text('Settings for this exercise', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _startRestTimer,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: const Color(0xFF1E1E22), borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('REST TIMER', style: TextStyle(fontSize: 10, color: Colors.grey, letterSpacing: 0.8)),
                              const SizedBox(height: 4),
                              Text(_restRemaining > 0 ? '${_restRemaining}s...' : '1:30', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFF1E1E22), borderRadius: BorderRadius.circular(12)),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('PROGRESSION', style: TextStyle(fontSize: 10, color: Colors.grey, letterSpacing: 0.8)),
                            SizedBox(height: 4),
                            Text('Linear', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Quick Log Set Row
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF141417), borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _wCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Weight (kg)', isDense: true))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _rCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Reps', isDense: true))),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    final w = double.tryParse(_wCtrl.text) ?? 0;
                    final r = int.tryParse(_rCtrl.text) ?? 10;
                    widget.onLogSet(w, r, 8);
                    _startRestTimer();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Logged ${ex.name} (${w}kg × $r)')));
                  },
                  child: const Text('Log Set'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const Text('How to', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (int i = 0; i < ex.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 12, backgroundColor: const Color(0xFF27272A), child: Text('${i + 1}', style: const TextStyle(fontSize: 12, color: Colors.white))),
                  const SizedBox(width: 12),
                  Expanded(child: Text(ex.steps[i], style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.4))),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _metaCol(String lbl, String val) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(lbl, style: const TextStyle(fontSize: 10, color: Colors.grey, letterSpacing: 1.0)),
          const SizedBox(height: 3),
          Text(val, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      );
}

// ============================================================================
// ANATOMICAL BODY MAP PAINTER (Matches 1000620177.jpg Front & Back Muscles)
// ============================================================================
class AnatomicalBodyPainter extends CustomPainter {
  final Set<String> selected;
  final Color highlight;
  AnatomicalBodyPainter({required this.selected, required this.highlight});

  @override
  void paint(Canvas canvas, Size size) {
    Paint fillFor(String m) => Paint()..color = selected.contains(m) ? highlight : const Color(0xFF94A3B8);
    final outline = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.6;
    final headPaint = Paint()..color = const Color(0xFF64748B);

    void drawMuscle(Path p, String m) {
      canvas.drawPath(p, fillFor(m));
      canvas.drawPath(p, outline);
    }

    final fx = size.width * 0.25, bx = size.width * 0.75, h = size.height;

    // FRONT HEAD
    canvas.drawOval(Rect.fromCenter(center: Offset(fx, h * 0.12), width: 28, height: 34), headPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(fx, h * 0.12), width: 28, height: 34), outline);

    // SHOULDERS (Delts)
    for (final s in [-1.0, 1.0]) {
      final p = Path()..addOval(Rect.fromCenter(center: Offset(fx + s * 32, h * 0.25), width: 20, height: 22));
      drawMuscle(p, 'Shoulders');
    }
    // CHEST (Pecs)
    for (final s in [-1.0, 1.0]) {
      final p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(fx + s * 13, h * 0.29), width: 22, height: 22), const Radius.circular(6)));
      drawMuscle(p, 'Chest');
    }
    // ABS (6-pack)
    final abs = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(fx, h * 0.42), width: 32, height: 42), const Radius.circular(8)));
    drawMuscle(abs, 'Abs');
    // BICEPS
    for (final s in [-1.0, 1.0]) {
      final p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(fx + s * 38, h * 0.37), width: 14, height: 38), const Radius.circular(6)));
      drawMuscle(p, 'Biceps');
    }
    // QUADS
    for (final s in [-1.0, 1.0]) {
      final p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(fx + s * 14, h * 0.64), width: 20, height: 58), const Radius.circular(8)));
      drawMuscle(p, 'Quads');
    }
    // CALVES (Front shin/outer calf)
    for (final s in [-1.0, 1.0]) {
      final p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(fx + s * 15, h * 0.85), width: 15, height: 40), const Radius.circular(7)));
      drawMuscle(p, 'Calves');
    }

    // BACK HEAD
    canvas.drawOval(Rect.fromCenter(center: Offset(bx, h * 0.12), width: 28, height: 34), headPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(bx, h * 0.12), width: 28, height: 34), outline);
    // BACK SHOULDERS
    for (final s in [-1.0, 1.0]) {
      final p = Path()..addOval(Rect.fromCenter(center: Offset(bx + s * 32, h * 0.25), width: 20, height: 22));
      drawMuscle(p, 'Shoulders');
    }
    // BACK / LATS
    final back = Path()
      ..moveTo(bx - 26, h * 0.24)..lineTo(bx + 26, h * 0.24)
      ..lineTo(bx + 18, h * 0.46)..lineTo(bx - 18, h * 0.46)..close();
    drawMuscle(back, 'Back');
    // TRICEPS
    for (final s in [-1.0, 1.0]) {
      final p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(bx + s * 38, h * 0.37), width: 14, height: 38), const Radius.circular(6)));
      drawMuscle(p, 'Triceps');
    }
    // GLUTES
    for (final s in [-1.0, 1.0]) {
      final p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(bx + s * 12, h * 0.53), width: 20, height: 22), const Radius.circular(8)));
      drawMuscle(p, 'Glutes');
    }
    // HAMSTRINGS
    for (final s in [-1.0, 1.0]) {
      final p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(bx + s * 14, h * 0.69), width: 19, height: 42), const Radius.circular(8)));
      drawMuscle(p, 'Hamstrings');
    }
    // CALVES
    for (final s in [-1.0, 1.0]) {
      final p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(bx + s * 15, h * 0.85), width: 15, height: 40), const Radius.circular(7)));
      drawMuscle(p, 'Calves');
    }
  }

  @override
  bool shouldRepaint(covariant AnatomicalBodyPainter old) => true;
}

// ============================================================================
// WHITE-LINE CHALK ANATOMICAL EXERCISE PAINTER (Matches 1000620179 & 1000620180)
// ============================================================================
class WhiteLineExercisePainter extends CustomPainter {
  final String pose;
  final double t;
  WhiteLineExercisePainter({required this.pose, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final s = (math.sin(t * math.pi * 2) + 1) / 2;
    final w = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2.4..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    final cx = size.width / 2, cy = size.height / 2;

    void capsule(Offset a, Offset b, double r) {
      final d = b - a;
      final len = d.distance;
      if (len < 1) return;
      final ang = d.direction;
      canvas.save();
      canvas.translate(a.dx, a.dy);
      canvas.rotate(ang);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-r * 0.4, -r, len + r * 0.8, r * 2), Radius.circular(r)), w);
      canvas.restore();
    }

    if (pose == 'bench') {
      // Bench outline
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy + 28), width: 110, height: 14), const Radius.circular(4)), w);
      final handY = cy - 4 - s * 42;
      canvas.drawCircle(Offset(cx - 46, cy + 12), 11, w);
      capsule(Offset(cx - 32, cy + 18), Offset(cx + 26, cy + 18), 11);
      capsule(Offset(cx + 28, cy + 18), Offset(cx + 52, cy + 44), 8);
      capsule(Offset(cx - 12, cy + 14), Offset(cx - 22, (cy + 14 + handY) / 2), 7);
      capsule(Offset(cx - 22, (cy + 14 + handY) / 2), Offset(cx - 12, handY), 6);
      // Dumbbell outline
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx - 12, handY), width: 28, height: 14), const Radius.circular(4)), w);
    } else if (pose == 'dip') {
      final drop = s * 22;
      canvas.drawLine(Offset(cx - 55, cy + 12), Offset(cx - 28, cy + 12), w);
      canvas.drawLine(Offset(cx + 28, cy + 12), Offset(cx + 55, cy + 12), w);
      canvas.drawCircle(Offset(cx, cy - 46 + drop), 11, w);
      capsule(Offset(cx, cy - 30 + drop), Offset(cx + 4, cy + 12 + drop), 13);
      capsule(Offset(cx + 4, cy + 14 + drop), Offset(cx - 8, cy + 44 + drop), 8);
      capsule(Offset(cx - 18, cy - 28 + drop), Offset(cx - 36, cy + 10), 6);
      capsule(Offset(cx + 18, cy - 28 + drop), Offset(cx + 36, cy + 10), 6);
    } else if (pose == 'pushup') {
      final drop = s * 24;
      canvas.drawLine(Offset(cx - 80, cy + 44), Offset(cx + 80, cy + 44), w);
      canvas.drawCircle(Offset(cx - 52, cy - 6 + drop), 10, w);
      capsule(Offset(cx - 36, cy + 4 + drop), Offset(cx + 34, cy + 20 + drop * 0.4), 11);
      capsule(Offset(cx + 36, cy + 22 + drop * 0.4), Offset(cx + 72, cy + 42), 7);
      capsule(Offset(cx - 32, cy + 6 + drop), Offset(cx - 36, cy + 44), 6);
    } else if (pose == 'pullup') {
      canvas.drawLine(Offset(cx - 65, cy - 52), Offset(cx + 65, cy - 52), w);
      final by = cy - 12 - s * 26;
      canvas.drawCircle(Offset(cx, by - 16), 10, w);
      capsule(Offset(cx, by), Offset(cx, by + 42), 12);
      capsule(Offset(cx, by + 44), Offset(cx, by + 80), 8);
      capsule(Offset(cx - 16, by + 2), Offset(cx - 28, cy - 50), 6);
      capsule(Offset(cx + 16, by + 2), Offset(cx + 28, cy - 50), 6);
    } else {
      final drop = (pose == 'squat' || pose == 'row') ? s * 28 : 0.0;
      canvas.drawCircle(Offset(cx, cy - 48 + drop), 10, w);
      capsule(Offset(cx, cy - 32 + drop), Offset(cx, cy + 8 + drop), 12);
      capsule(Offset(cx - 10, cy + 10 + drop), Offset(cx - 16, cy + 56), 8);
      capsule(Offset(cx + 10, cy + 10 + drop), Offset(cx + 16, cy + 56), 8);
      final armLift = pose == 'ohp' ? -s * 34 : (pose == 'curl' ? s * 24 : 0.0);
      capsule(Offset(cx - 16, cy - 28 + drop), Offset(cx - 24, cy + armLift), 6);
      capsule(Offset(cx + 16, cy - 28 + drop), Offset(cx + 24, cy + armLift), 6);
    }
  }

  @override
  bool shouldRepaint(covariant WhiteLineExercisePainter old) => old.t != t || old.pose != pose;
}
