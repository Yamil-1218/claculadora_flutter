import 'package:flutter/material.dart';
import 'package:expressions/expressions.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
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
  String display = '';

  void onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        display = '';
      } else if (value == '⌫') {
        if (display.isNotEmpty) {
          display = display.substring(0, display.length - 1);
        }
      } else if (value == '=') {
        if (display.isEmpty) return;
        display = _evaluateExpression(display);
      } else {
        if (_isOperator(value) && display.isNotEmpty && _isOperator(display[display.length - 1])) {
          return;
        }
        display += value;
      }
    });
  }

  bool _isOperator(String char) {
    return ['+', '-', '*', '/'].contains(char);
  }

  String _evaluateExpression(String formula) {
    try {
      String exp = formula.replaceAll('×', '*').replaceAll('÷', '/');
      
      // Inserción de multiplicación implícita para jerarquía correcta
      exp = exp.replaceAllMapped(RegExp(r'(\d)\('), (m) => '${m[1]}*(');
      exp = exp.replaceAllMapped(RegExp(r'\)(\d)'), (m) => ')*${m[1]}');
      exp = exp.replaceAllMapped(RegExp(r'\)\('), (m) => ')*(');

      final expression = Expression.parse(exp);
      const evaluator = ExpressionEvaluator();
      final result = evaluator.eval(expression, {});

      if (result == double.infinity || result.toString() == 'NaN') return 'Error: Div/0';
      
      String resStr = result.toString();
      return resStr.endsWith('.0') ? resStr.substring(0, resStr.length - 2) : resStr;
    } catch (e) {
      return 'Error';
    }
  }

  // Widget de botón MODIFICADO para ser redondo
  Widget buildButton(String text, {Color? color}) {
    return ElevatedButton(
      onPressed: () => onButtonPressed(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? Colors.grey[900],
        shape: const CircleBorder(), // <--- FORMA REDONDA
        padding: const EdgeInsets.all(20),
        elevation: 5,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 26, 
          color: Colors.white,
          fontWeight: FontWeight.w400
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;

    final List<Map<String, dynamic>> buttons = [
      {'label': '(', 'color': Colors.blueGrey[700]},
      {'label': ')', 'color': Colors.blueGrey[700]},
      {'label': '⌫', 'color': Colors.orange[900]},
      {'label': 'C', 'color': Colors.red[900]},
      {'label': '7', 'color': null},
      {'label': '8', 'color': null},
      {'label': '9', 'color': null},
      {'label': '/', 'color': Colors.orange[700]},
      {'label': '4', 'color': null},
      {'label': '5', 'color': null},
      {'label': '6', 'color': null},
      {'label': '*', 'color': Colors.orange[700]},
      {'label': '1', 'color': null},
      {'label': '2', 'color': null},
      {'label': '3', 'color': null},
      {'label': '-', 'color': Colors.orange[700]},
      {'label': '0', 'color': null},
      {'label': '.', 'color': null},
      {'label': '=', 'color': Colors.green[700]},
      {'label': '+', 'color': Colors.orange[700]},
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Pantalla de resultados
            Expanded(
              flex: 3,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                child: SingleChildScrollView(
                  reverse: true,
                  scrollDirection: Axis.horizontal,
                  child: Text(
                    display.isEmpty ? '0' : display,
                    style: TextStyle(
                      fontSize: orientation == Orientation.portrait ? 80 : 50,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

            // Teclado de botones redondos
            Expanded(
              flex: 7,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    // Ratio 1.0 asegura que el contenedor sea cuadrado y el círculo no se deforme
                    childAspectRatio: 1.0, 
                  ),
                  itemCount: buttons.length,
                  itemBuilder: (context, index) {
                    return buildButton(
                      buttons[index]['label'],
                      color: buttons[index]['color'],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}