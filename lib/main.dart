import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101114),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF9F0A),
          surface: Color(0xFF101114),
        ),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  static const _buttonRows = <List<String>>[
    ['AC', '+/-', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['00', '0', '.', '='],
  ];

  String _display = '0';
  String _expression = '';
  double? _storedValue;
  String? _pendingOperator;
  bool _startNewEntry = true;

  void _press(String key) {
    setState(() {
      if (_display == 'Error' && key != 'AC') {
        _clear();
      }

      if (key == 'AC') {
        _clear();
      } else if (key == '+/-') {
        _toggleSign();
      } else if (key == '%') {
        _applyPercent();
      } else if (key == '.') {
        _enterDecimal();
      } else if (key == '=') {
        _calculate();
      } else if (_isOperator(key)) {
        _selectOperator(key);
      } else {
        _enterDigit(key);
      }
    });
  }

  bool _isOperator(String key) => const ['÷', '×', '−', '+'].contains(key);

  void _clear() {
    _display = '0';
    _expression = '';
    _storedValue = null;
    _pendingOperator = null;
    _startNewEntry = true;
  }

  void _enterDigit(String digit) {
    if (_startNewEntry) {
      _display = digit == '00' ? '0' : digit;
      _startNewEntry = false;
      return;
    }

    if (_display == '0') {
      _display = digit == '00' ? '0' : digit;
    } else if (_display.replaceAll('-', '').length < 12) {
      _display += digit;
    }
  }

  void _enterDecimal() {
    if (_startNewEntry) {
      _display = '0.';
      _startNewEntry = false;
    } else if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void _toggleSign() {
    if (_display == '0' || _display == 'Error') return;
    _display = _display.startsWith('-')
        ? _display.substring(1)
        : '-$_display';
    _startNewEntry = false;
  }

  void _applyPercent() {
    final value = double.tryParse(_display);
    if (value == null) return;
    _display = _format(value / 100);
    _startNewEntry = true;
  }

  void _selectOperator(String operator) {
    final currentValue = double.tryParse(_display);
    if (currentValue == null) return;

    if (_pendingOperator != null && !_startNewEntry && _storedValue != null) {
      final result = _performCalculation(_storedValue!, currentValue);
      if (result == null) {
        _showError();
        return;
      }
      _display = _format(result);
      _storedValue = result;
    } else {
      _storedValue = currentValue;
    }

    _pendingOperator = operator;
    _expression = '$_display $operator';
    _startNewEntry = true;
  }

  void _calculate() {
    final storedValue = _storedValue;
    final operator = _pendingOperator;
    final currentValue = double.tryParse(_display);
    if (storedValue == null || operator == null || currentValue == null) {
      return;
    }

    final result = _performCalculation(storedValue, currentValue);
    if (result == null) {
      _showError();
      return;
    }

    _expression = '$_display =';
    _display = _format(result);
    _storedValue = null;
    _pendingOperator = null;
    _startNewEntry = true;
  }

  double? _performCalculation(double left, double right) {
    switch (_pendingOperator) {
      case '+':
        return left + right;
      case '−':
        return left - right;
      case '×':
        return left * right;
      case '÷':
        return right == 0 ? null : left / right;
      default:
        return null;
    }
  }

  void _showError() {
    _display = 'Error';
    _expression = 'Cannot divide by zero';
    _storedValue = null;
    _pendingOperator = null;
    _startNewEntry = true;
  }

  String _format(double value) {
    if (!value.isFinite) return 'Error';
    if (value.abs() >= 1e12) return value.toStringAsExponential(5);
    return value
        .toStringAsFixed(8)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Calculator',
                  style: TextStyle(
                    color: Color(0xFF9B9CA3),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: 28,
                        child: Text(
                          _expression,
                          style: const TextStyle(
                            color: Color(0xFF8C8D94),
                            fontSize: 18,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _display,
                          key: const ValueKey('calculator-display'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 68,
                            fontWeight: FontWeight.w300,
                            height: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: Column(
                  children: [
                    for (final row in _buttonRows)
                      Expanded(
                        child: Row(
                          children: [
                            for (final key in row)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: _CalculatorButton(
                                    label: key,
                                    onPressed: () => _press(key),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isOperator = const ['÷', '×', '−', '+', '='].contains(label);
    final isUtility = const ['AC', '+/-', '%'].contains(label);

    return SizedBox.expand(
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: isOperator
              ? const Color(0xFFFF9F0A)
              : isUtility
              ? const Color(0xFF34363D)
              : const Color(0xFF1C1D22),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
