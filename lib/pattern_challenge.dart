import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color _card = Color(0xFF151C30);
const Color _purple = Color(0xFF8B5CF6);
const Color _green = Color(0xFF34D399);
const Color _gold = Color(0xFFFBBF24);

class PatternQuestion {
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  const PatternQuestion({
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });
}

class PatternQuizResult {
  final int score;
  final int total;

  const PatternQuizResult({
    required this.score,
    required this.total,
  });

  bool get passed => score >= 7;
}

// Ten questions are generated for each level.
List<PatternQuestion> buildPatternQuestions(int level) {
  final questions = <PatternQuestion>[];

  for (int i = 0; i < 10; i++) {
    if (level == 1 && i == 0) {
      questions.add(const PatternQuestion(
        question: 'Which shape comes next?\n●, ■, ●, ■, ?',
        options: [
          '● Circle',
          '■ Square',
          '▲ Triangle',
          '◆ Diamond',
        ],
        answerIndex: 0,
        explanation:
            'Circle and square alternate. The next shape is a circle.',
      ));
      continue;
    }

    if (level == 1 && i == 1) {
      questions.add(const PatternQuestion(
        question: 'Complete the letter pattern:\nA, C, A, C, ?',
        options: ['A', 'B', 'C', 'D'],
        answerIndex: 0,
        explanation: 'The letters A and C alternate.',
      ));
      continue;
    }

    late List<int> terms;
    late int answer;
    late String explanation;

    switch (level) {
      case 1:
        {
          final start = 3 + i;
          final step = 2 + (i % 3);

          terms = List.generate(
            4,
            (n) => start + n * step,
          );

          answer = start + 4 * step;
          explanation =
              'Add $step to each number to get the next number.';
          break;
        }

      case 2:
        {
          final start = 10 + 2 * i;
          final step = 4 + (i % 5);

          terms = List.generate(
            4,
            (n) => start + n * step,
          );

          answer = start + 4 * step;
          explanation =
              'This is an arithmetic pattern. Add $step each time.';
          break;
        }

      case 3:
        {
          final start = 2 + (i % 4);

          terms = [
            start,
            start * 2,
            start * 4,
            start * 8,
          ];

          answer = start * 16;
          explanation = 'Multiply each number by 2.';
          break;
        }

      case 4:
        {
          final base = 2 + i;

          terms = List.generate(
            4,
            (n) => (base + n) * (base + n),
          );

          answer = (base + 4) * (base + 4);
          explanation = 'These are consecutive square numbers.';
          break;
        }

      case 5:
        {
          final base = 2 + (i % 5);

          terms = [
            base * base * base,
            (base + 1) * (base + 1) * (base + 1),
            (base + 2) * (base + 2) * (base + 2),
            (base + 3) * (base + 3) * (base + 3),
          ];

          final next = base + 4;
          answer = next * next * next;
          explanation = 'These are consecutive cube numbers.';
          break;
        }

      case 6:
        {
          final start = 10 + i;
          final initialGap = 2 + (i % 4);
          final values = <int>[start];

          int gap = initialGap;

          for (int n = 0; n < 4; n++) {
            values.add(values.last + gap);
            gap += 2;
          }

          terms = values.take(4).toList();
          answer = values[4];

          explanation =
              'The differences increase by 2, starting with $initialGap.';
          break;
        }

      case 7:
        {
          final start = 10 + i;

          terms = [
            start,
            start + 2,
            start + 7,
            start + 9,
          ];

          answer = start + 14;
          explanation = 'Add 2 and 5 alternately.';
          break;
        }

      case 8:
        {
          final values = <int>[1 + i, 2 + i];

          while (values.length < 5) {
            values.add(
              values[values.length - 1] +
                  values[values.length - 2],
            );
          }

          terms = values.take(4).toList();
          answer = values[4];

          explanation =
              'Each new number is the sum of the previous two numbers.';
          break;
        }

      case 9:
        {
          final values = <int>[2 + i];

          for (int n = 0; n < 4; n++) {
            final last = values.last;

            if (n.isEven) {
              values.add(last * 2);
            } else {
              values.add(last + 3);
            }
          }

          terms = values.take(4).toList();
          answer = values[4];

          explanation = 'Multiply by 2, then add 3, and repeat.';
          break;
        }

      default:
        {
          final values = <int>[2 + i];

          for (int n = 0; n < 4; n++) {
            values.add(values.last * 2 + 1);
          }

          terms = values.take(4).toList();
          answer = values[4];

          explanation = 'Multiply by 2 and add 1 each time.';
          break;
        }
    }

    final int delta = answer ~/ 5 < 2 ? 2 : answer ~/ 5;

    final int lower = answer - delta > 0
        ? answer - delta
        : answer + 3 * delta;

    questions.add(
      PatternQuestion(
        question: 'Find the next number:\n${terms.join(', ')}, ?',
        options: [
          '${answer + delta}',
          '$lower',
          '$answer',
          '${answer + 2 * delta}',
        ],
        answerIndex: 2,
        explanation: explanation,
      ),
    );
  }

  return questions;
}

// ==================== LEVEL MAP ====================

class PatternLevelMapScreen extends StatefulWidget {
  final Future<void> Function(int points) onXpEarned;

  const PatternLevelMapScreen({
    super.key,
    required this.onXpEarned,
  });

  @override
  State<PatternLevelMapScreen> createState() =>
      _PatternLevelMapScreenState();
}

class _PatternLevelMapScreenState
    extends State<PatternLevelMapScreen> {
  int _highestUnlockedLevel = 1;

  final Set<int> _completedLevels = <int>{};

  bool _loading = true;

  static const String _unlockKey =
      'codequest_pattern_unlocked_level';

  static const String _completedKey =
      'codequest_pattern_completed_levels';

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();

    final storedLevel = prefs.getInt(_unlockKey) ?? 1;

    final highest = storedLevel < 1
        ? 1
        : storedLevel > 10
            ? 10
            : storedLevel;

    final saved =
        prefs.getStringList(_completedKey) ?? <String>[];

    final completed = <int>{};

    for (final item in saved) {
      final value = int.tryParse(item);

      if (value != null && value >= 1 && value <= 10) {
        completed.add(value);
      }
    }

    if (!mounted) return;

    setState(() {
      _highestUnlockedLevel = highest;

      _completedLevels
        ..clear()
        ..addAll(completed);

      _loading = false;
    });
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
      _unlockKey,
      _highestUnlockedLevel,
    );

    final saved = _completedLevels
        .map((level) => level.toString())
        .toList()
      ..sort();

    await prefs.setStringList(_completedKey, saved);
  }

  Future<void> _playLevel(int level) async {
    final result = await Navigator.push<PatternQuizResult>(
      context,
      MaterialPageRoute(
        builder: (_) => PatternLevelQuizScreen(level: level),
      ),
    );

    if (result == null || !mounted) return;

    if (!result.passed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You scored ${result.score}/10. '
            'Get 7 correct to pass. Try again!',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final bool firstCompletion =
        !_completedLevels.contains(level);

    setState(() {
      _completedLevels.add(level);

      if (level >= _highestUnlockedLevel &&
          _highestUnlockedLevel < 10) {
        _highestUnlockedLevel = level + 1;
      }
    });

    await _saveProgress();

    if (firstCompletion) {
      await widget.onXpEarned(30);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          level == 10
              ? 'All 10 levels completed! Great work!'
              : firstCompletion
                  ? 'Level passed! +30 XP. Next level unlocked!'
                  : 'Level passed again! Keep practising!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _completedLevels.length / 10;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pattern Challenge'),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF6539CF),
                        Color(0xFF2463EB),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.grid_view_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'FIND THE PATTERN',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Solve each level, learn the rules and '
                        'unlock the next challenge.',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '${_completedLevels.length}/10 levels completed',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          color: _gold,
                          backgroundColor: Colors.white24,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$_highestUnlockedLevel of 10 levels unlocked',
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                const Text(
                  'YOUR LEVEL MAP',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(),
                  itemCount: 10,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.15,
                  ),
                  itemBuilder: (context, index) {
                    final level = index + 1;

                    final unlocked =
                        level <= _highestUnlockedLevel;

                    final completed =
                        _completedLevels.contains(level);

                    final Color tileColor = completed
                        ? const Color(0xFF123B32)
                        : unlocked
                            ? _card
                            : const Color(0xFF101525);

                    final Color iconColor = completed
                        ? _green
                        : unlocked
                            ? _purple
                            : Colors.white30;

                    return Material(
                      color: tileColor,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        onTap: unlocked
                            ? () => _playLevel(level)
                            : null,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(18),
                            border: Border.all(
                              color: completed
                                  ? _green.withValues(alpha: 0.5)
                                  : unlocked
                                      ? _purple.withValues(
                                          alpha: 0.4,
                                        )
                                      : Colors.white10,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Icon(
                                completed
                                    ? Icons.check_circle_rounded
                                    : unlocked
                                        ? Icons.play_circle_fill_rounded
                                        : Icons.lock_rounded,
                                color: iconColor,
                                size: 32,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'LEVEL $level',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                completed
                                    ? 'COMPLETED'
                                    : unlocked
                                        ? 'TAP TO PLAY'
                                        : 'LOCKED',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: completed
                                      ? _green
                                      : unlocked
                                          ? Colors.white70
                                          : Colors.white30,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (unlocked && !completed) ...[
                                const SizedBox(height: 4),
                                const Text(
                                  'Pass: 7/10',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.white54,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                const Text(
                  'Each level has 10 questions. Get at least 7 correct '
                  'to pass. You earn 30 XP the first time you pass '
                  'each level.',
                  style: TextStyle(
                    color: Colors.white60,
                    height: 1.5,
                  ),
                ),
              ],
            ),
    );
  }
}

// ==================== LEVEL QUIZ ====================

class PatternLevelQuizScreen extends StatefulWidget {
  final int level;

  const PatternLevelQuizScreen({
    super.key,
    required this.level,
  });

  @override
  State<PatternLevelQuizScreen> createState() =>
      _PatternLevelQuizScreenState();
}

class _PatternLevelQuizScreenState
    extends State<PatternLevelQuizScreen> {
  late final List<PatternQuestion> _questions;

  int _questionIndex = 0;
  int _score = 0;
  int? _selectedIndex;
  bool _answerChecked = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _questions = buildPatternQuestions(widget.level);
  }

  void _checkOrNext() {
    final question = _questions[_questionIndex];

    if (!_answerChecked) {
      if (_selectedIndex == null) return;

      setState(() {
        _answerChecked = true;

        if (_selectedIndex == question.answerIndex) {
          _score++;
        }
      });

      return;
    }

    if (_questionIndex < _questions.length - 1) {
      setState(() {
        _questionIndex++;
        _selectedIndex = null;
        _answerChecked = false;
      });
    } else {
      setState(() {
        _finished = true;
      });
    }
  }

  void _retry() {
    setState(() {
      _questionIndex = 0;
      _score = 0;
      _selectedIndex = null;
      _answerChecked = false;
      _finished = false;
    });
  }

  void _returnToMap() {
    Navigator.pop(
      context,
      PatternQuizResult(
        score: _score,
        total: _questions.length,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      final passed = _score >= 7;

      return Scaffold(
        appBar: AppBar(
          title: Text('Level ${widget.level} Results'),
          automaticallyImplyLeading: false,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  passed
                      ? Icons.emoji_events_rounded
                      : Icons.psychology_rounded,
                  size: 82,
                  color: passed ? _gold : _purple,
                ),
                const SizedBox(height: 22),
                Text(
                  passed
                      ? 'LEVEL PASSED!'
                      : 'KEEP PRACTISING!',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Your score: $_score/${_questions.length}',
                  style: const TextStyle(fontSize: 23),
                ),
                const SizedBox(height: 10),
                Text(
                  passed
                      ? 'Great job! Return to the level map '
                          'to save your progress.'
                      : 'You need at least 7 correct answers. '
                          'Review the explanations and try again.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _returnToMap,
                    icon: const Icon(Icons.map_rounded),
                    label: const Text('Back to Level Map'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try Again'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = _questions[_questionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pattern Challenge · Level ${widget.level}',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QUESTION ${_questionIndex + 1} OF ${_questions.length}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white60,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Score: $_score',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (_questionIndex + 1) / _questions.length,
            minHeight: 7,
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Text(
              question.question,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 22),
          for (int i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton(
                onPressed: _answerChecked
                    ? null
                    : () => setState(() => _selectedIndex = i),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.all(16),
                  side: BorderSide(
                    color: _answerChecked &&
                            i == question.answerIndex
                        ? _green
                        : _answerChecked && i == _selectedIndex
                            ? Colors.redAccent
                            : i == _selectedIndex
                                ? _purple
                                : Colors.white24,
                  ),
                ),
                child: Text(
                  '${String.fromCharCode(65 + i)}. '
                  '${question.options[i]}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          if (_answerChecked) ...[
            const SizedBox(height: 8),
            Text(
              _selectedIndex == question.answerIndex
                  ? 'Correct! Great job!'
                  : 'Correct answer: '
                      '${question.options[question.answerIndex]}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _selectedIndex == question.answerIndex
                    ? _green
                    : Colors.orangeAccent,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              question.explanation,
              style: const TextStyle(
                color: Colors.white70,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _selectedIndex == null
                  ? null
                  : _checkOrNext,
              child: Text(
                !_answerChecked
                    ? 'Check Answer'
                    : _questionIndex == _questions.length - 1
                        ? 'See Results'
                        : 'Next Question',
              ),
            ),
          ),
        ],
      ),
    );
  }
}