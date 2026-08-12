import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const FocusFlowApp());
}

class FocusFlowApp extends StatelessWidget {
  const FocusFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FocusFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF09090E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFA855F7),
          secondary: Color(0xFFEC4899),
          surface: Color(0xFF191826),
        ),
      ),
      home: const FocusFlowHomePage(),
    );
  }
}

class Task {
  final int id;
  String text;
  bool isCompleted;
  bool isActive;

  Task({
    required this.id,
    required this.text,
    this.isCompleted = false,
    this.isActive = false,
  });
}

class FocusFlowHomePage extends StatefulWidget {
  const FocusFlowHomePage({super.key});

  @override
  State<FocusFlowHomePage> createState() => _FocusFlowHomePageState();
}

class _FocusFlowHomePageState extends State<FocusFlowHomePage> {
  // Timer State
  String _currentMode = 'pomodoro'; // 'pomodoro', 'short', 'long'
  int _timeLeft = 25 * 60;
  int _duration = 25 * 60;
  bool _isRunning = false;
  Timer? _timer;

  // Active Sound State
  String? _activeSound; // 'rain', 'waves', 'white', null

  // Task List
  final List<Task> _tasks = [
    Task(id: 1, text: 'Flutter ilovani tekshirish', isCompleted: false, isActive: true),
    Task(id: 2, text: 'Taymer tugmalarini bosish', isCompleted: false, isActive: false),
  ];

  final TextEditingController _taskController = TextEditingController();

  final Map<String, Map<String, dynamic>> _modesConfig = {
    'pomodoro': {
      'name': 'Focus',
      'duration': 25 * 60,
      'colors': [Color(0xFFA855F7), Color(0xFFEC4899)],
    },
    'short': {
      'name': 'Short Break',
      'duration': 5 * 60,
      'colors': [Color(0xFF10B981), Color(0xFF34D399)],
    },
    'long': {
      'name': 'Long Break',
      'duration': 15 * 60,
      'colors': [Color(0xFF3B82F6), Color(0xFF60A5FA)],
    },
  };

  void _selectMode(String mode) {
    _pauseTimer();
    setState(() {
      _currentMode = mode;
      _duration = _modesConfig[mode]!['duration'];
      _timeLeft = _duration;
    });
  }

  void _startTimer() {
    if (_isRunning) return;
    setState(() {
      _isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _handleTimerComplete();
      }
    });
  }

  void _pauseTimer() {
    if (!_isRunning) return;
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _pauseTimer();
    } else {
      _startTimer();
    }
  }

  void _resetTimer() {
    _pauseTimer();
    setState(() {
      _timeLeft = _duration;
    });
  }

  void _skipTimer() {
    _pauseTimer();
    final modes = ['pomodoro', 'short', 'long'];
    final nextIndex = (modes.indexOf(_currentMode) + 1) % modes.length;
    _selectMode(modes[nextIndex]);
  }

  void _handleTimerComplete() {
    _pauseTimer();
    if (_currentMode == 'pomodoro') {
      _selectMode('short');
      _showAlert('Focus Finished!', 'Time for a short break.');
    } else {
      _selectMode('pomodoro');
      _showAlert('Break Over!', 'Let\'s get back to work.');
    }
  }

  void _showAlert(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF191826),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Task methods
  void _addTask() {
    final text = _taskController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      final isFirst = _tasks.isEmpty;
      if (isFirst) {
        for (var t in _tasks) {
          t.isActive = false;
        }
      }
      _tasks.add(Task(
        id: DateTime.now().millisecondsSinceEpoch,
        text: text,
        isActive: isFirst,
      ));
      _taskController.clear();
    });
  }

  void _deleteTask(int id) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        final wasActive = _tasks[index].isActive;
        _tasks.removeAt(index);
        if (wasActive && _tasks.isNotEmpty) {
          _tasks[0].isActive = true;
        }
      }
    });
  }

  void _toggleTaskComplete(int id) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == id);
      task.isCompleted = !task.isCompleted;
      if (task.isCompleted && task.isActive) {
        task.isActive = false;
        final nextActive = _tasks.firstWhere((t) => !t.isCompleted, orElse: () => Task(id: -1, text: ''));
        if (nextActive.id != -1) nextActive.isActive = true;
      } else if (!task.isCompleted) {
        final hasActive = _tasks.any((t) => t.isActive && !t.isCompleted);
        if (!hasActive) {
          for (var t in _tasks) {
            t.isActive = false;
          }
          task.isActive = true;
        }
      }
    });
  }

  void _selectActiveTask(int id) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == id);
      if (task.isCompleted) return;
      for (var t in _tasks) {
        t.isActive = false;
      }
      task.isActive = true;
    });
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeTask = _tasks.firstWhere((t) => t.isActive && !t.isCompleted, orElse: () => Task(id: -1, text: ''));
    final activeTaskText = activeTask.id != -1 ? activeTask.text : 'No task selected';
    final colors = _modesConfig[_currentMode]!['colors'] as List<Color>;

    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF09090E), Color(0xFF141322)],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.flash_on, color: Color(0xFFA855F7)),
                        SizedBox(width: 8),
                        Text(
                          'FocusFlow',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFA855F7).withOpacity(0.12),
                        border: Border.all(color: const Color(0xFFA855F7).withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _modesConfig[_currentMode]!['name'].toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFFC084FC),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Timer Panel
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF191826).withOpacity(0.45),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.06)),
                  ),
                  child: Column(
                    children: [
                      // Mode buttons
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          children: ['pomodoro', 'short', 'long'].map((mode) {
                            final name = _modesConfig[mode]!['name'];
                            final active = _currentMode == mode;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => _selectMode(mode),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: active ? Colors.white.withOpacity(0.06) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: active ? Colors.white : Colors.grey[400],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Circular Timer display
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 200,
                            height: 200,
                            child: CustomPaint(
                              painter: TimerPainter(
                                progress: (_duration - _timeLeft) / _duration,
                                colors: colors,
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatTime(_timeLeft),
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -1,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                constraints: const BoxConstraints(maxWidth: 140),
                                child: Text(
                                  activeTaskText,
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: _resetTimer,
                            icon: const Icon(Icons.refresh),
                            color: Colors.grey[300],
                            iconSize: 24,
                            padding: const EdgeInsets.all(12),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.05),
                              side: BorderSide(color: Colors.white.withOpacity(0.06)),
                            ),
                          ),
                          const SizedBox(width: 20),
                          IconButton(
                            onPressed: _toggleTimer,
                            icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                            color: Colors.white,
                            iconSize: 32,
                            padding: const EdgeInsets.all(16),
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFFA855F7),
                              shadowColor: const Color(0xFFA855F7).withOpacity(0.35),
                              elevation: 8,
                            ),
                          ),
                          const SizedBox(width: 20),
                          IconButton(
                            onPressed: _skipTimer,
                            icon: const Icon(Icons.skip_next),
                            color: Colors.grey[300],
                            iconSize: 24,
                            padding: const EdgeInsets.all(12),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.05),
                              side: BorderSide(color: Colors.white.withOpacity(0.06)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Ambient sound section
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 4.0),
                      child: Text(
                        'Focus Sounds',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildSoundCard('rain', 'Rain', Icons.cloud_outlined),
                        const SizedBox(width: 10),
                        _buildSoundCard('waves', 'Waves', Icons.waves),
                        const SizedBox(width: 10),
                        _buildSoundCard('white', 'Noise', Icons.air),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Tasks list header + form
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 4.0),
                        child: Text(
                          'Tasks',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Input form
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _taskController,
                              style: const TextStyle(fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Add a new task...',
                                hintStyle: TextStyle(color: Colors.grey[600]),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                fillColor: Colors.black.withOpacity(0.2),
                                filled: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.white.withOpacity(0.06)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFA855F7)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: _addTask,
                            icon: const Icon(Icons.add),
                            color: Colors.white,
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFFA855F7),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Tasks List view
                      Expanded(
                        child: ListView.builder(
                          itemCount: _tasks.length,
                          itemBuilder: (context, index) {
                            final task = _tasks[index];
                            return GestureDetector(
                              onTap: () => _selectActiveTask(task.id),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF191826).withOpacity(0.45),
                                  border: Border.all(
                                    color: task.isActive
                                        ? const Color(0xFFA855F7).withOpacity(0.4)
                                        : Colors.white.withOpacity(0.06),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => _toggleTaskComplete(task.id),
                                      child: Container(
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: task.isCompleted ? const Color(0xFF10B981) : Colors.transparent,
                                          border: Border.all(
                                            color: task.isCompleted ? const Color(0xFF10B981) : Colors.grey,
                                            width: 2,
                                          ),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: task.isCompleted
                                            ? const Icon(Icons.check, size: 14, color: Colors.white)
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        task.text,
                                        style: TextStyle(
                                          fontSize: 14,
                                          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                          color: task.isCompleted ? Colors.grey : Colors.white,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _deleteTask(task.id),
                                      icon: const Icon(Icons.delete_outline, size: 18),
                                      color: Colors.grey[500],
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSoundCard(String sound, String title, IconData icon) {
    final active = _activeSound == sound;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activeSound = active ? null : sound;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFA855F7).withOpacity(0.1) : const Color(0xFF191826).withOpacity(0.45),
            border: Border.all(
              color: active ? const Color(0xFFA855F7).withOpacity(0.5) : Colors.white.withOpacity(0.06),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: active ? const Color(0xFFC084FC) : Colors.grey),
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: active ? const Color(0xFFC084FC) : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TimerPainter extends CustomPainter {
  final double progress;
  final List<Color> colors;

  TimerPainter({required this.progress, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 8.0;

    // Background circle
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    // Foreground arc
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);
    final paint = Paint()
      ..shader = SweepGradient(
        colors: colors,
        startAngle: -1.570796, // -pi/2 (top)
        endAngle: 4.712389,   // 3pi/2 (full circle)
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -1.570796, // start angle (top)
      progress * 2 * 3.1415926535,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant TimerPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.colors != colors;
  }
}
