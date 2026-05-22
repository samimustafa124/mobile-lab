import 'package:flutter/material.dart';

void main() {
  runApp(const BMICalculatorApp());
}

class BMICalculatorApp extends StatelessWidget {
  const BMICalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab Exam BMI Calculator',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const BMIScreen(),
    );
  }
}

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  // Dynamic State variables
  double _height = 170.0; // in cm
  double _weight = 65.0;  // in kg
  double _bmiResult = 0.0;
  String _bmiCategory = "";
  Color _categoryColor = Colors.transparent;

  // Calculation Logic
  void _calculateBMI() {
    // Formula: BMI = weight (kg) / [height (m)]²
    double heightInMeters = _height / 100;
    double calculatedBmi = _weight / (heightInMeters * heightInMeters);

    String category;
    Color displayColor;

    // Classification boundaries
    if (calculatedBmi < 18.5) {
      category = "Underweight";
      displayColor = Colors.orange;
    } else if (calculatedBmi >= 18.5 && calculatedBmi < 24.9) {
      category = "Normal Weight";
      displayColor = Colors.green;
    } else if (calculatedBmi >= 25 && calculatedBmi < 29.9) {
      category = "Overweight";
      displayColor = Colors.amber;
    } else {
      category = "Obese";
      displayColor = Colors.red;
    }

    // Trigger UI updates
    setState(() {
      _bmiResult = calculatedBmi;
      _bmiCategory = category;
      _categoryColor = displayColor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BMI Calculator'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. STATLESS WIDGET COMPONENT USED HERE
            const SectionHeader(title: "Adjust Your Metrics"),
            const SizedBox(height: 20),

            // Height Selection (Slider)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Height: ${_height.toStringAsFixed(0)} cm',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      value: _height,
                      min: 100,
                      max: 220,
                      activeColor: Colors.teal,
                      onChanged: (newValue) {
                        setState(() {
                          _height = newValue;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Weight Selection (Slider)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Weight: ${_weight.toStringAsFixed(0)} kg',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      value: _weight,
                      min: 30,
                      max: 150,
                      activeColor: Colors.teal,
                      onChanged: (newValue) {
                        setState(() {
                          _weight = newValue;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),

            // Calculate Action Button
            ElevatedButton(
              onPressed: _calculateBMI,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'CALCULATE',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            const SizedBox(height: 30),

            // Result Display Block
            if (_bmiResult > 0)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _categoryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _categoryColor, width: 2),
                ),
                child: Column(
                  children: [
                    const Text(
                      'YOUR BMI RESULT',
                      style: TextStyle(fontSize: 14, letterSpacing: 1.5, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _bmiResult.toStringAsFixed(1),
                      style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: _categoryColor),
                    ),
                    Text(
                      _bmiCategory.toUpperCase(),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _categoryColor),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;

  // Constructor with key pass-through
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Colors.teal,
        letterSpacing: 0.5,
      ),
    );
  }
}