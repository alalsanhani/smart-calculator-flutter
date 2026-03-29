import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:camera/camera.dart';
import 'dart:async';

late List<CameraDescription> _cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    _cameras = await availableCameras();
  } catch (e) {
    _cameras = [];
    print("Error initializing cameras: $e");
  }
  runApp(const SmartCalculatorApp());
}

class SmartCalculatorApp extends StatelessWidget {
  const SmartCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'الآلة الحاسبة الذكية',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.blueGrey[900],
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String _timeString = "";
  String _gregorianDate = "";
  String _hijriDate = "";
  String _equation = "0";
  String _result = "0";
  bool _isScientific = false;

  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) => _updateTime());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateTime() {
    final DateTime now = DateTime.now();
    final HijriCalendar hijri = HijriCalendar.now();
    setState(() {
      _timeString = DateFormat('HH:mm:ss').format(now);
      _gregorianDate = DateFormat('yyyy-MM-dd').format(now);
      _hijriDate = "${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} هـ";
    });
  }

  void _buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == "C") {
        _equation = "0";
        _result = "0";
      } else if (buttonText == "⌫") {
        if (_equation.isNotEmpty && _equation != "0") {
          _equation = _equation.substring(0, _equation.length - 1);
        }
        if (_equation.isEmpty) {
          _equation = "0";
        }
      } else if (buttonText == "=") {
        String expression = _equation;
        expression = expression.replaceAll('×', '*');
        expression = expression.replaceAll('÷', '/');

        try {
          Parser p = Parser();
          Expression exp = p.parse(expression);
          ContextModel cm = ContextModel();
          double eval = exp.evaluate(EvaluationType.REAL, cm);
          _result = eval.toString();
          if (_result.endsWith(".0")) {
            _result = _result.substring(0, _result.length - 2);
          }
        } catch (e) {
          _result = "خطأ";
        }
      } else {
        if (_equation == "0") {
          _equation = buttonText;
        } else {
          _equation = _equation + buttonText;
        }
      }
    });
  }

  Widget buildButton(String buttonText, double buttonHeight, Color buttonColor, {double fontSize = 24}) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.08 * buttonHeight,
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: buttonColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextButton(
        onPressed: () => _buttonPressed(buttonText),
        child: Text(
          buttonText,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الآلة الحاسبة الذكية'),
        backgroundColor: Colors.blueGrey[900],
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt),
            onPressed: () {
              if (_cameras.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('لا توجد كاميرا متاحة')),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CameraScreen(cameras: _cameras)),
                );
              }
            },
          ),
          const Center(child: Text("علمي")),
          Switch(
            value: _isScientific,
            activeColor: Colors.blueAccent,
            onChanged: (value) {
              setState(() {
                _isScientific = value;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Time and Date Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.blueGrey[900],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_timeString, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                    const Icon(Icons.access_time, color: Colors.cyanAccent),
                  ],
                ),
                const SizedBox(height: 5),
                Text("📅 ميلادي: $_gregorianDate", style: const TextStyle(fontSize: 14, color: Colors.white70)),
                Text("🌙 هجري: $_hijriDate", style: const TextStyle(fontSize: 14, color: Colors.white70)),
              ],
            ),
          ),
          
          // Calculator Display
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(_equation, style: const TextStyle(fontSize: 32, color: Colors.white54)),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(_result, style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
          
          // Scientific Panel
          if (_isScientific)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 5,
                childAspectRatio: 1.5,
                children: [
                  scientificButton("sin"),
                  scientificButton("cos"),
                  scientificButton("tan"),
                  scientificButton("log"),
                  scientificButton("ln"),
                  scientificButton("sqrt"),
                  scientificButton("("),
                  scientificButton(")"),
                  scientificButton("^"),
                  scientificButton("pi"),
                ],
              ),
            ),

          // Standard Buttons
          Container(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: buildButton("C", 1, Colors.redAccent)),
                          Expanded(child: buildButton("⌫", 1, Colors.orangeAccent)),
                          Expanded(child: buildButton("÷", 1, Colors.blueAccent)),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(child: buildButton("7", 1, Colors.grey[850]!)),
                          Expanded(child: buildButton("8", 1, Colors.grey[850]!)),
                          Expanded(child: buildButton("9", 1, Colors.grey[850]!)),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(child: buildButton("4", 1, Colors.grey[850]!)),
                          Expanded(child: buildButton("5", 1, Colors.grey[850]!)),
                          Expanded(child: buildButton("6", 1, Colors.grey[850]!)),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(child: buildButton("1", 1, Colors.grey[850]!)),
                          Expanded(child: buildButton("2", 1, Colors.grey[850]!)),
                          Expanded(child: buildButton("3", 1, Colors.grey[850]!)),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(child: buildButton(".", 1, Colors.grey[850]!)),
                          Expanded(child: buildButton("0", 1, Colors.grey[850]!)),
                          Expanded(child: buildButton("00", 1, Colors.grey[850]!)),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      buildButton("×", 1, Colors.blueAccent),
                      buildButton("-", 1, Colors.blueAccent),
                      buildButton("+", 1, Colors.blueAccent),
                      buildButton("=", 2.1, Colors.greenAccent),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget scientificButton(String text) {
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.blueGrey[800],
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextButton(
        onPressed: () => _buttonPressed(text),
        child: Text(text, style: const TextStyle(color: Colors.cyan, fontSize: 14)),
      ),
    );
  }
}

class CameraScreen extends StatefulWidget {
  final List<CameraDescription> cameras;
  const CameraScreen({super.key, required this.cameras});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController controller;

  @override
  void initState() {
    super.initState();
    controller = CameraController(widget.cameras[0], ResolutionPreset.medium);
    controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('الكاميرا'), backgroundColor: Colors.blueGrey[900]),
      body: Stack(
        children: [
          CameraPreview(controller),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: FloatingActionButton(
                backgroundColor: Colors.white,
                onPressed: () async {
                  try {
                    final image = await controller.takePicture();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم حفظ الصورة في: ${image.path}')),
                    );
                  } catch (e) {
                    print(e);
                  }
                },
                child: const Icon(Icons.camera, color: Colors.black, size: 30),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
