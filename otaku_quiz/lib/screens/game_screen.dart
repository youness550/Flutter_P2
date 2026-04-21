import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/game_provider.dart';
import '../models/question.dart';
import '../utils/constants.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  final int level;
  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int questionIndex = 0;
  int timeLeft = 10;
  Timer? _timer;
  List<Question> levelQuestions = [];

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<GameProvider>(context, listen: false);
    String difficulty = widget.level <= 10 ? 'easy' : widget.level <= 20 ? 'medium' : 'hard';
    levelQuestions = provider.questions.where((q) => q.difficulty == difficulty).toList();
    levelQuestions.shuffle();
    levelQuestions = levelQuestions.take(10).toList();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        timeLeft--;
      });
      if (timeLeft == 0) {
        _nextQuestion();
      }
    });
  }

  void _answer(int index) {
    final provider = Provider.of<GameProvider>(context, listen: false);
    provider.answerQuestion(index, levelQuestions[questionIndex].correctIndex);
    _nextQuestion();
  }

  void _nextQuestion() {
    _timer?.cancel();
    if (questionIndex < levelQuestions.length - 1) {
      setState(() {
        questionIndex++;
        timeLeft = 10;
      });
      _startTimer();
    } else {
      final provider = Provider.of<GameProvider>(context, listen: false);
      provider.completeLevel();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ResultScreen(score: provider.score)),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (levelQuestions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    Question question = levelQuestions[questionIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text('Level ${widget.level}'),
        backgroundColor: primaryColor,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Time: $timeLeft',
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (question.type == 'image' && question.imageUrl != null)
              CachedNetworkImage(
                imageUrl: question.imageUrl!,
                height: 200,
                placeholder: (context, url) => const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            const SizedBox(height: 20),
            Text(
              question.question,
              style: const TextStyle(fontSize: 24, color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ...question.choices.asMap().entries.map((entry) {
              int index = entry.key;
              String choice = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: ElevatedButton(
                  onPressed: () => _answer(index),
                  child: Text(choice),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}