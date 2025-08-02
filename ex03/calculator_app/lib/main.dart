import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';


void main() {
  runApp(CalculatorApp());
}

class CalculatorApp extends StatefulWidget
{
  @override
  CalculatorAppState createState() => CalculatorAppState();
}

class CalculatorAppState extends State<CalculatorApp> {
  double result = 0;
  String input = '';
  bool hasCalculated = false;

  void inputKey(String key) {
    setState(() {
      if (hasCalculated && _isNumber(key)) {
        input = '';
        result = 0;
        hasCalculated = false;
      }

      if (input == 'Error') {
        input = '';
      }

      if (key == 'C') {
        _clearLast();
      } else if (key == 'AC') {
        _clearAll();
      } else if (key == '=') {
        _equals();
      } else {
        _addToInput(key);
      }
    });
  }

  void _clearLast() {
    if (input.isNotEmpty) {
      input = input.substring(0, input.length - 1);
    }
    hasCalculated = false;
  }

  void _clearAll() {
    input = '';
    result = 0;
    hasCalculated = false;
  }

  void _equals() {
    if (input.isEmpty) return;

    String processedInput = input;
    while (processedInput.isNotEmpty && _isOperator(processedInput[processedInput.length - 1])) {
      processedInput = processedInput.substring(0, processedInput.length - 1);
    }

    if (processedInput.isEmpty) return;

    calculate(processedInput);
  }

  void _addToInput(String key) {
    String lastChar = input.isNotEmpty ? input[input.length - 1] : '';

    if (_isNumber(key)) {
      _addNumber(key);
    }
    else if (key == '.') {
      _addDecimal();
    }
    else if (_isOperator(key)) {
      _addOperator(key, lastChar);
    }
  }

  void _addNumber(String key) {
    if (input == '0' && key != '0') {
      input = key;
    } else {
      input += key;
    }
    hasCalculated = false;
  }

  void _addDecimal() {
    String lastChar = input.isNotEmpty ? input[input.length - 1] : '';

    if (input.isEmpty || _isOperator(lastChar)) {
      input += '0.';
    }
    else if (!_currentNumberHasDecimal()) {
      input += '.';
    }
    hasCalculated = false;
  }

  void _addOperator(String key, String lastChar) {
    if (input.isEmpty) {
      if (key == '-') {
        input += key;
      }
      return;
    }

    if (_isOperator(lastChar)) {
      if (key == '-' && lastChar != '-') {
        input += key;
      } else {
        input = input.substring(0, input.length - 1) + key;
      }
    }
    else if (lastChar == '.') {
      input += key;
    }
    else {
      input += key;
    }
    hasCalculated = false;
  }

  bool _isNumber(String char) {
    return RegExp(r'[0-9]').hasMatch(char);
  }

  bool _isOperator(String char) {
    return ['+', '-', 'x', '/'].contains(char);
  }

  bool _currentNumberHasDecimal() {
    List<String> parts = input.split(RegExp(r'[+\-x/]'));
    if (parts.isNotEmpty) {
      String lastPart = parts.last;
      return lastPart.contains('.');
    }
    return false;
  }

  void calculate(String expression) {
    try {
      if (expression.isEmpty) return;

      String processedExpression = expression.replaceAll('x', '*');
      processedExpression = _cleanExpression(processedExpression);

      if (!_isValidExpression(processedExpression)) {
        throw Exception('Invalid expression');
      }

      Expression exp = Parser().parse(processedExpression);
      double _result = exp.evaluate(EvaluationType.REAL, ContextModel());

      if (_result.isInfinite || _result.isNaN) {
        throw Exception('Math error');
      }

      if (_result.abs() > 1e15) {
        throw Exception('Number too large');
      }

      setState(() {
        result = _result;
        hasCalculated = true;
      });

      print("Result: $_result");
    } catch (e) {
      print("Error: $e");
      setState(() {
        input = 'Error';
        result = 0;
        hasCalculated = false;
      });
    }
  }

  String _cleanExpression(String expression) {
    expression = expression.replaceAll('--', '+');
    expression = expression.replaceAll('+-', '-');
    expression = expression.replaceAll('-+', '-');
    expression = expression.replaceAll('++', '+');

    return expression;
  }

  bool _isValidExpression(String expression) {
    if (expression.isEmpty) return false;

    if (RegExp(r'^[+\-*/\.]+$').hasMatch(expression)) return false;

    if (!RegExp(r'^[0-9+\-*/.]+$').hasMatch(expression)) return false;

    String lastChar = expression[expression.length - 1];
    if (['+', '*', '/'].contains(lastChar)) return false;

    if (expression.contains('..')) return false;

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      home: Scaffold(
        appBar: AppBar(
          title: Column(
            children: [
              Center(
                child: Text(
                  'Calculator',
                  style: TextStyle(
                      fontSize: 24,
                      color: Colors.white
                  ),
                ),
              )
            ],
          ),
          backgroundColor: Color.fromARGB(255, 96, 125, 139),
        ),
        body: Flex(
          direction: Axis.vertical,
          children: [
            Flexible(
              flex: 1,
              child: Container(
                  width: double.infinity,
                  color: Color.fromARGB(255, 55, 71, 79),
                  child: Column(
                    children: [
                      Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 16.0, bottom: 5.0),
                            child: Text(
                              input,
                              style: TextStyle(
                                  fontSize: 32,
                                  color: Color.fromARGB(255, 91, 118, 131)
                              ),
                            ),
                          )
                      ),
                      Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 16.0, bottom: 5.0),
                            child: Text(
                              result.toString(),
                              style: TextStyle(
                                  fontSize: 32,
                                  color: Color.fromARGB(255, 91, 118, 131)
                              ),
                            ),
                          )
                      ),
                    ],
                  )
              ),
            ),
            Flexible(
              flex: 1,
              child: Container(
                  width: double.infinity,
                  color: Color.fromARGB(255, 96, 125, 139),
                  child: Flex(
                    direction: Axis.horizontal,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Flex(
                        direction: Axis.vertical,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Flexible(
                              flex: 1,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size(0, 0),
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  backgroundColor: Colors.transparent,
                                ),
                                onPressed: () {
                                  print("Button pressed: 7");
                                  inputKey("7");
                                },
                                child: Text(
                                  '7',
                                  style: TextStyle(
                                    color: Colors.black,
                                  ),
                                ),
                              )
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: 4");
                                inputKey("4");
                              },
                              child: Text(
                                '4',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: 1");
                                inputKey("1");
                              },
                              child: Text(
                                '1',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: 0");
                                inputKey("0");
                              },
                              child: Text(
                                '0',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Flex(
                        direction: Axis.vertical,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: 8");
                                inputKey("8");
                              },
                              child: Text(
                                '8',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: 5");
                                inputKey("5");
                              },
                              child: Text(
                                '5',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: 2");
                                inputKey("2");
                              },
                              child: Text(
                                '2',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: .");
                                inputKey(".");
                              },
                              child: Text(
                                '.',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Flex(
                        direction: Axis.vertical,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: 9");
                                inputKey("9");
                              },
                              child: Text(
                                '9',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: 6");
                                inputKey("6");
                              },
                              child: Text(
                                '6',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: 3");
                                inputKey("3");
                              },
                              child: Text(
                                '3',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: 00");
                                inputKey("00");
                              },
                              child: Text(
                                '00',
                                style: TextStyle(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Flex(
                        direction: Axis.vertical,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: C");
                                inputKey("C");
                              },
                              child: Text(
                                'C',
                                style: TextStyle(
                                    color: Color.fromARGB(255, 169, 42, 44)
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: +");
                                inputKey("+");
                              },
                              child: Text(
                                '+',
                                style: TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: x");
                                inputKey("x");
                              },
                              child: Text(
                                'x',
                                style: TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: =");
                                inputKey("=");
                              },
                              child: Text(
                                '=',
                                style: TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Flex(
                        direction: Axis.vertical,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: AC");
                                inputKey("AC");
                              },
                              child: Text(
                                'AC',
                                style: TextStyle(
                                    color: Color.fromARGB(255, 169, 42, 44)
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: -");
                                inputKey("-");
                              },
                              child: Text(
                                '-',
                                style: TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: () {
                                print("Button pressed: /");
                                inputKey("/");
                              },
                              child: Text(
                                '/',
                                style: TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: Colors.transparent,
                              ),
                              onPressed: null,
                              child: Text(
                                '',
                                style: TextStyle(
                                    color: Colors.transparent
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  )
              ),
            ),
          ],
        ),
      ),
    );
  }
}