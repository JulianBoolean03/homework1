import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

/// Root widget for the Calculator application.
/// Uses a StatefulWidget to manage the theme toggle (light/dark mode).
class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  // Track whether dark mode is enabled (Feature 1: Theme Toggle)
  bool _isDarkMode = false;

  /// Toggle between light and dark themes
  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      // Light theme color scheme
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
      ),
      // Dark theme color scheme
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1C1C1E),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      // Switch theme based on user toggle
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: CalculatorScreen(
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

/// The main calculator screen containing the display and button grid.
/// This is a StatefulWidget because it manages calculator state:
/// - The current display text
/// - The first operand, operator, and second operand
/// - Whether the user just pressed equals or encountered an error
class CalculatorScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const CalculatorScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // --- State Variables ---
  String _displayText = '0'; // Text shown on the calculator display
  String _firstOperand = '';  // Stores the first number entered
  String _operator = '';      // Stores the selected operator (+, -, ×, ÷)
  String _secondOperand = ''; // Stores the second number entered
  bool _shouldResetDisplay = false; // Flag to reset display on next number press
  bool _hasError = false;     // Flag indicating an error state (Feature 3)

  /// Resets all calculator state to initial values (Feature 2: C/AC Button)
  void _clearAll() {
    setState(() {
      _displayText = '0';
      _firstOperand = '';
      _operator = '';
      _secondOperand = '';
      _shouldResetDisplay = false;
      _hasError = false;
    });
  }

  /// Handles number button presses (0-9).
  /// Appends the digit to the current number being entered.
  void _onNumberPressed(String number) {
    setState(() {
      // If there's an error, clear everything first
      if (_hasError) {
        _clearAll();
      }

      // If display should reset (after pressing operator or equals), start fresh
      if (_shouldResetDisplay) {
        _displayText = number;
        _shouldResetDisplay = false;
      } else {
        // Replace initial '0' with the pressed number, or append to existing
        if (_displayText == '0') {
          _displayText = number;
        } else {
          _displayText += number;
        }
      }

      // Store the number in the appropriate operand
      if (_operator.isEmpty) {
        _firstOperand = _displayText;
      } else {
        _secondOperand = _displayText;
      }
    });
  }

  /// Handles operator button presses (+, -, ×, ÷).
  /// Stores the first operand and selected operator.
  void _onOperatorPressed(String op) {
    setState(() {
      // If there's an error, do nothing
      if (_hasError) return;

      // If we already have both operands and an operator, calculate first
      if (_firstOperand.isNotEmpty &&
          _operator.isNotEmpty &&
          _secondOperand.isNotEmpty) {
        _calculateResult();
        // If calculation caused an error, stop here
        if (_hasError) return;
      }

      // Store the current display as first operand and set the operator
      _firstOperand = _displayText;
      _operator = op;
      _shouldResetDisplay = true;
      _secondOperand = '';
    });
  }

  /// Performs the arithmetic calculation when equals is pressed.
  /// Handles error cases like division by zero (Feature 3: Error Handling).
  void _calculateResult() {
    // Feature 3: Error Handling - Check for incomplete expression
    if (_firstOperand.isEmpty || _operator.isEmpty || _secondOperand.isEmpty) {
      return; // Do nothing if expression is not complete
    }

    double num1 = double.parse(_firstOperand);
    double num2 = double.parse(_secondOperand);
    double result;

    // Perform the arithmetic operation based on the selected operator
    switch (_operator) {
      case '+':
        result = num1 + num2;
        break;
      case '-':
        result = num1 - num2;
        break;
      case '×':
        result = num1 * num2;
        break;
      case '÷':
        // Feature 3: Error Handling - Division by zero check
        if (num2 == 0) {
          setState(() {
            _displayText = 'Cannot divide by 0';
            _hasError = true;
            _firstOperand = '';
            _operator = '';
            _secondOperand = '';
          });
          return;
        }
        result = num1 / num2;
        break;
      default:
        return;
    }

    // Format result: show as integer if it's a whole number, otherwise as decimal
    String resultText;
    if (result == result.toInt().toDouble()) {
      resultText = result.toInt().toString();
    } else {
      resultText = result.toString();
    }

    setState(() {
      _displayText = resultText;
      _firstOperand = resultText;
      _operator = '';
      _secondOperand = '';
      _shouldResetDisplay = true;
    });
  }

  /// Handles the equals button press
  void _onEqualsPressed() {
    if (_hasError) return;
    _calculateResult();
  }

  /// Handles the percentage button press - converts current number to percentage
  void _onPercentPressed() {
    if (_hasError) return;
    setState(() {
      double current = double.parse(_displayText);
      double result = current / 100;
      String resultText;
      if (result == result.toInt().toDouble()) {
        resultText = result.toInt().toString();
      } else {
        resultText = result.toString();
      }
      _displayText = resultText;
      if (_operator.isEmpty) {
        _firstOperand = resultText;
      } else {
        _secondOperand = resultText;
      }
    });
  }

  /// Toggles the sign of the current number (positive/negative)
  void _onPlusMinusPressed() {
    if (_hasError) return;
    setState(() {
      if (_displayText == '0') return;
      if (_displayText.startsWith('-')) {
        _displayText = _displayText.substring(1);
      } else {
        _displayText = '-$_displayText';
      }
      if (_operator.isEmpty) {
        _firstOperand = _displayText;
      } else {
        _secondOperand = _displayText;
      }
    });
  }

  /// Handles the decimal point button press
  void _onDecimalPressed() {
    if (_hasError) return;
    setState(() {
      if (_shouldResetDisplay) {
        _displayText = '0.';
        _shouldResetDisplay = false;
      } else if (!_displayText.contains('.')) {
        _displayText += '.';
      }
      if (_operator.isEmpty) {
        _firstOperand = _displayText;
      } else {
        _secondOperand = _displayText;
      }
    });
  }

  /// Dispatches button presses to the appropriate handler based on button label
  void _onButtonPressed(String label) {
    if (label == 'C') {
      _clearAll();
    } else if (label == '±') {
      _onPlusMinusPressed();
    } else if (label == '%') {
      _onPercentPressed();
    } else if (label == '.') {
      _onDecimalPressed();
    } else if (label == '=') {
      _onEqualsPressed();
    } else if (label == '+' ||
        label == '-' ||
        label == '×' ||
        label == '÷') {
      _onOperatorPressed(label);
    } else {
      _onNumberPressed(label);
    }
  }

  /// Returns the appropriate button colors based on button type and theme
  Color _getButtonColor(String label) {
    bool isDark = widget.isDarkMode;

    // Operator buttons (right column): orange
    if (label == '÷' || label == '×' || label == '-' || label == '+' || label == '=') {
      return const Color(0xFFFF9500);
    }
    // Top row function buttons (C, ±, %): light gray / dark gray
    if (label == 'C' || label == '±' || label == '%') {
      return isDark ? const Color(0xFF505050) : const Color(0xFFD4D4D2);
    }
    // Number buttons: dark gray in dark mode, white in light mode
    return isDark ? const Color(0xFF333333) : Colors.white;
  }

  /// Returns the text color for a given button
  Color _getTextColor(String label) {
    bool isDark = widget.isDarkMode;

    // Operator buttons: white text
    if (label == '÷' || label == '×' || label == '-' || label == '+' || label == '=') {
      return Colors.white;
    }
    // Top row function buttons: black text in both themes
    if (label == 'C' || label == '±' || label == '%') {
      return isDark ? Colors.white : Colors.black;
    }
    // Number buttons: white in dark mode, black in light mode
    return isDark ? Colors.white : Colors.black;
  }

  /// Builds an individual calculator button widget.
  /// Uses LayoutBuilder to make buttons responsive to different screen sizes.
  Widget _buildButton(String label, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        // Using InkWell for button press visual feedback
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Scale button height based on available width for responsiveness
            double buttonHeight = constraints.maxWidth * 0.75;
            // Clamp to reasonable bounds
            buttonHeight = buttonHeight.clamp(50.0, 85.0);
            return Material(
              color: _getButtonColor(label),
              borderRadius: BorderRadius.circular(16),
              elevation: widget.isDarkMode ? 0 : 2,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _onButtonPressed(label),
                child: Container(
                  height: buttonHeight,
                  alignment: flex > 1 ? Alignment.centerLeft : Alignment.center,
                  padding: flex > 1 ? const EdgeInsets.only(left: 28) : null,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      color: _getTextColor(label),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = widget.isDarkMode;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Feature 1: Theme Toggle Button - sun/moon icon in top right
            Padding(
              padding: const EdgeInsets.only(right: 12.0, top: 8.0),
              child: Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: Icon(
                    isDark ? Icons.wb_sunny : Icons.nightlight_round,
                    color: isDark ? Colors.yellow : Colors.blueGrey,
                    size: 28,
                  ),
                  onPressed: widget.onToggleTheme,
                  tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                ),
              ),
            ),

            // Display area - shows the current number or result
            Expanded(
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                  _displayText,
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w300,
                    color: _hasError
                        ? Colors.red // Show errors in red (Feature 3)
                        : (isDark ? Colors.white : Colors.black),
                  ),
                  maxLines: 1,
                ),
                ),
              ),
            ),

            // Button grid - 4 columns matching the expected calculator layout
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Column(
                children: [
                  // Row 1: C, ±, %, ÷
                  Row(
                    children: [
                      _buildButton('C'),
                      _buildButton('±'),
                      _buildButton('%'),
                      _buildButton('÷'),
                    ],
                  ),
                  // Row 2: 7, 8, 9, ×
                  Row(
                    children: [
                      _buildButton('7'),
                      _buildButton('8'),
                      _buildButton('9'),
                      _buildButton('×'),
                    ],
                  ),
                  // Row 3: 4, 5, 6, -
                  Row(
                    children: [
                      _buildButton('4'),
                      _buildButton('5'),
                      _buildButton('6'),
                      _buildButton('-'),
                    ],
                  ),
                  // Row 4: 1, 2, 3, +
                  Row(
                    children: [
                      _buildButton('1'),
                      _buildButton('2'),
                      _buildButton('3'),
                      _buildButton('+'),
                    ],
                  ),
                  // Row 5: 0 (wide), ., =
                  Row(
                    children: [
                      _buildButton('0', flex: 2),
                      _buildButton('.'),
                      _buildButton('='),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
