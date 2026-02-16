import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stateful Widget',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const CounterWidget(),
    );
  }
}

class CounterWidget extends StatefulWidget {
  const CounterWidget({super.key});

  @override
  _CounterWidgetState createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  int _counter = 0;
  final List<int> _history = []; // bonus challenge
  final TextEditingController _controller = TextEditingController(); // level 3

  
  // level 2
  Color get counterColor {
    if (_counter == 0) return Colors.red;
    if (_counter > 50) return Colors.green;
    return Colors.black;
  }

  void _updateState(int newValue, {bool saveToHistory = true}) {
    // save history before changing the value if requested
    if (saveToHistory) {
      _history.add(_counter);
    }

    if (newValue > 100) {
      _showSnackBar("Limit Reached!");
      newValue = 100; 
    } else if (newValue < 0) {
      newValue = 0;
    }

    setState(() {
      _counter = newValue;
    });
  }

  void _undo() {
    if (_history.isNotEmpty) {
      setState(() {
        _counter = _history.removeLast(); // bonus - revert to previous value
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _controller.dispose(); // best practice cleanup
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stateful Widget'),
      ),
      body: SingleChildScrollView( 
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 50),
            Center(
              child: Container(
                color: Colors.blue.shade100, // light blue for better contrast
                padding: const EdgeInsets.all(20),
                child: Text(
                  '$_counter',
                  style: TextStyle(
                    fontSize: 50.0,
                    color: counterColor, // level 2
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            Slider(
              min: 0,
              max: 100,
              value: _counter.toDouble(),
              
              // save history before the drag starts
              onChangeStart: (double value) {
                 _history.add(_counter);
              },
              
              // update UI while dragging
              onChanged: (double value) {
                _updateState(value.toInt(), saveToHistory: false);
              },
              
              activeColor: Colors.blue,
              inactiveColor: Colors.red,
            ),
            
            // level 1 - buttons inside a row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _updateState(_counter + 1),
                  child: const Text("+1"),
                ),
                ElevatedButton(
                  onPressed: () => _updateState(_counter - 1), // level 2
                  child: const Text("-1"),
                ),
                ElevatedButton(
                  onPressed: () => _updateState(0),
                  child: const Text("Reset"),
                ),
                ElevatedButton(
                  onPressed: _history.isEmpty ? null : _undo, // bonus implementation
                  child: const Text("Undo"),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // custom input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Enter custom number",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      // level 3 - handles non-numbers safely
                      final int? val = int.tryParse(_controller.text);
                      if (val != null) {
                        _updateState(val);
                        _controller.clear();
                      }
                    },
                    child: const Text("Set Value"),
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