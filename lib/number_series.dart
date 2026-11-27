import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color _nsCard = Color(0xFF151C30);
const Color _nsPurple = Color(0xFF8B5CF6);
const Color _nsGreen = Color(0xFF34D399);
const Color _nsGold = Color(0xFFFBBF24);

// ==================== QUESTION MODEL ====================

class NumberSeriesQuestion {
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  const NumberSeriesQuestion({
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });
}

class NumberSeriesResult {
  final int score;
  final int total;

  const NumberSeriesResult({
    required this.score,
    required this.total,
  });

  bool get passed => score >= 7;
}

// ==================== QUESTION GENERATOR ====================

List<NumberSeriesQuestion> buildNumberSeriesQuestions(int level) {
  final questions = <NumberSeriesQuestion>[];

  for (int i = 0; i < 10; i++) {
    late List<int> terms;
    late int answer;
    late String explanation;

    switch (level) {
      case 1:
        {
          final start = 2 + i;
          final step = 2 + (i % 3);

          terms = List.generate(4, (n) => start + n * step);
          answer = start + 4 * step;
          explanation = 'Add $step to each number.';
          break;
        }

      case 2:
        {
          final start = 10 + i * 2;
          final step = 4 + (i % 5);

          terms = List.generate(4, (n) => start + n * step);
          answer = start + 4 * step;
          explanation = 'The common difference is $step.';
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
          explanation = 'Each number is multiplied by 2.';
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
          final base = 1 + (i % 5);

          terms = List.generate(
            4,
            (n) => (base + n) * (base + n) * (base + n),
          );

          final next = base + 4;
          answer = next * next * next;
          explanation = 'These are consecutive cube numbers.';
          break;
        }

      case 6:
        {
          final start = 10 + i;
          final firstGap = 2 + (i % 4);
          final values = <int>[start];
          var gap = firstGap;

          for (int n = 0; n < 4; n++) {
            values.add(values.last + gap);
            gap += 2;
          }

          terms = values.take(4).toList();
          answer = values[4];
          explanation =
              'The gaps increase by 2, starting from $firstGap.';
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
              'Each new number is the sum of the previous two.';
          break;
        }

      case 9:
        {
          final values = <int>[2 + i];

          for (int n = 0; n < 4; n++) {
            if (n.isEven) {
              values.add(values.last * 2);
            } else {
              values.add(values.last + 3);
            }
          }

          terms = values.take(4).toList();
          answer = values[4];
          explanation = 'Multiply by 2, then add 3. Repeat.';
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

    final delta = (answer ~/ 5) < 2 ? 2 : answer ~/ 5;

    final lower = answer - delta > 0
        ? answer - delta
        : answer + 3 * delta;

    questions.add(
      NumberSeriesQuestion(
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

class NumberSeriesLevelMapScreen extends StatefulWidget {
  final Future<void> Function(int points) onXpEarned;

  const NumberSeriesLevelMapScreen({
    super.key,
    required this.onXpEarned,
  });

  @override
  State<NumberSeriesLevelMapScreen> createState() =>
      _NumberSeriesLevelMapScreenState();
}

class _NumberSeriesLevelMapScreenState
    extends State<NumberSeriesLevelMapScreen> {
  int _highestUnlocked = 1;
  final Set<int> _completed = <int>{};
  bool _loading = true;

  static const String _unlockKey =
      'intellix_number_series_unlocked_level';

  static const String _completedKey =
      'intellix_number_series_completed_levels';

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();

    final savedLevel = prefs.getInt(_unlockKey) ?? 1;

    final unlocked = savedLevel.clamp(1, 10);

    final savedLevels =
        prefs.getStringList(_completedKey) ?? <String>[];

    final completed = <int>{};

    for (final item in savedLevels) {
      final level = int.tryParse(item);

      if (level != null && level >= 1 && level <= 10) {
        completed.add(level);
      }
    }

    if (!mounted) return;

    setState(() {
      _highestUnlocked = unlocked;
      _completed
        ..clear()
        ..addAll(completed);
      _loading = false;
    });
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_unlockKey, _highestUnlocked);

    final levels = _completed
        .map((level) => level.toString())
        .toList()
      ..sort();

    await prefs.setStringList(_completedKey, levels);
  }

  Future<void> _openLevel(int level) async {
    final result = await Navigator.push<NumberSeriesResult>(
      context,
      MaterialPageRoute(
        builder: (_) => NumberSeriesQuizScreen(level: level),
      ),
    );

    if (result == null || !mounted) return;

    if (!result.passed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Score: ${result.score}/10. Pass ke liye 7 correct chahiye.',
          ),
        ),
      );
      return;
    }

    final firstCompletion = !_completed.contains(level);

    setState(() {
      _completed.add(level);

      if (level >= _highestUnlocked && _highestUnlocked < 10) {
        _highestUnlocked = level + 1;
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
              ? 'All 10 levels completed!'
              : firstCompletion
                  ? 'Level passed! +30 XP. Next level unlocked!'
                  : 'Level passed again! Keep practising!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _completed.length / 10;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Number Series'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.format_list_numbered,
                        color: Colors.white,
                        size: 40,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'NUMBER MASTER',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Discover the rule, find the next number '
                        'and unlock new challenges.',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '${_completed.length}/10 levels completed',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          color: _nsGold,
                          backgroundColor: Colors.white24,
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$_highestUnlocked of 10 levels unlocked',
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
                  physics: const NeverScrollableScrollPhysics(),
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
                    final unlocked = level <= _highestUnlocked;
                    final completed = _completed.contains(level);

                    final Color tileColor = completed
                        ? const Color(0xFF123B32)
                        : unlocked
                            ? _nsCard
                            : const Color(0xFF101525);

                    final Color iconColor = completed
                        ? _nsGreen
                        : unlocked
                            ? _nsPurple
                            : Colors.white30;

                    return Material(
                      color: tileColor,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        onTap: unlocked ? () => _openLevel(level) : null,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: completed
                                  ? _nsGreen.withValues(alpha: 0.5)
                                  : unlocked
                                      ? _nsPurple.withValues(alpha: 0.4)
                                      : Colors.white10,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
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
                                  color: completed
                                      ? _nsGreen
                                      : unlocked
                                          ? Colors.white70
                                          : Colors.white30,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (unlocked && !completed) ...[
                                const SizedBox(height: 4),
                                const Text(
                                  'Pass: 7/10',
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 10,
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
                  'Har level mein 10 questions hain. '
                  '7 ya usse zyada correct answers par level pass hoga. '
                  'Pehli baar pass karne par 30 XP milega.',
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

// ==================== QUIZ SCREEN ====================

class NumberSeriesQuizScreen extends StatefulWidget {
  final int level;

  const NumberSeriesQuizScreen({
    super.key,
    required this.level,
  });

  @override
  State<NumberSeriesQuizScreen> createState() =>
      _NumberSeriesQuizScreenState();
}

class _NumberSeriesQuizScreenState
    extends State<NumberSeriesQuizScreen> {
  late final List<NumberSeriesQuestion> _questions;

  int _questionIndex = 0;
  int _score = 0;
  int? _selectedIndex;
  bool _answerChecked = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _questions = buildNumberSeriesQuestions(widget.level);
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
      NumberSeriesResult(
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
                  color: passed ? _nsGold : _nsPurple,
                ),
                const SizedBox(height: 22),
                Text(
                  passed ? 'LEVEL PASSED!' : 'KEEP PRACTISING!',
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
                      ? 'Great job! Back to the level map to save progress.'
                      : 'At least 7 correct answers chahiye. '
                          'Explanations dekho aur try again karo.',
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
        title: Text('Number Series · Level ${widget.level}'),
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
                  color: _nsGold,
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
              color: _nsCard,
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
                    color: _answerChecked && i == question.answerIndex
                        ? _nsGreen
                        : _answerChecked && i == _selectedIndex
                            ? Colors.redAccent
                            : i == _selectedIndex
                                ? _nsPurple
                                : Colors.white24,
                  ),
                ),
                child: Text(
                  '${String.fromCharCode(65 + i)}. ${question.options[i]}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          if (_answerChecked) ...[
            const SizedBox(height: 8),
            Text(
              _selectedIndex == question.answerIndex
                  ? 'Correct! Great job!'
                  : 'Correct answer: ${question.options[question.answerIndex]}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _selectedIndex == question.answerIndex
                    ? _nsGreen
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