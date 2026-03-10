
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.blue,
        scaffoldBackgroundColor: Colors.black,
        textTheme: GoogleFonts.vt323TextTheme(
          Theme.of(context).textTheme,
        ).copyWith(
          headlineLarge: const TextStyle(
            color: Colors.blue,
            fontSize: 48,
          ),
          bodyLarge: const TextStyle(
            color: Colors.blue,
            fontSize: 24,
          ),
        ),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final ValueNotifier<String> _expression = ValueNotifier<String>('');

  void _onButtonPressed(String buttonText) {
    if (buttonText == 'C') {
      _expression.value = '';
    } else if (buttonText == '⌫') {
      if (_expression.value.isNotEmpty) {
        _expression.value =
            _expression.value.substring(0, _expression.value.length - 1);
      }
    } else if (buttonText == '=') {
      try {
        final expression = _expression.value.replaceAll('×', '*').replaceAll('÷', '/');
        final parser = ShuntingYardParser();
        final ast = parser.parse(expression);
        final evaluator = const RealEvaluator();
        final result = evaluator.eval(ast, ContextModel());
        _expression.value = result.toString();
      } catch (e) {
        _expression.value = 'Error';
      }
    } else {
      _expression.value += buttonText;
    }
  }

  Widget _buildButton(String buttonText) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4.0),
        child: OutlinedButton(
          onPressed: () => _onButtonPressed(buttonText),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.blue,
            side: const BorderSide(color: Colors.blue),
            padding: const EdgeInsets.all(24.0),
          ),
          child: Text(
            buttonText,
            style: const TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Calculator',
          style: GoogleFonts.vt323(color: Colors.blue),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16.0),
              alignment: Alignment.bottomRight,
              child: ValueListenableBuilder<String>(
                valueListenable: _expression,
                builder: (context, value, child) {
                  return Text(
                    value.isEmpty ? '0' : value,
                    style: Theme.of(context).textTheme.headlineLarge,
                  );
                },
              ),
            ),
          ),
          Column(
            children: [
              Row(
                children: [
                  _buildButton('7'),
                  _buildButton('8'),
                  _buildButton('9'),
                  _buildButton('÷'),
                ],
              ),
              Row(
                children: [
                  _buildButton('4'),
                  _buildButton('5'),
                  _buildButton('6'),
                  _buildButton('×'),
                ],
              ),
              Row(
                children: [
                  _buildButton('1'),
                  _buildButton('2'),
                  _buildButton('3'),
                  _buildButton('-'),
                ],
              ),
              Row(
                children: [
                  _buildButton('C'),
                  _buildButton('0'),
                  _buildButton('⌫'),
                  _buildButton('+'),
                ],
              ),
               Row(
                children: [
                  _buildButton('='),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
