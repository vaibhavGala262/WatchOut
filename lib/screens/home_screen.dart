import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'navigation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _destinationController = TextEditingController();
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    // Auto-init services
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().init();
    });
  }

  void _startListening() async {
    final provider = context.read<AppProvider>();
    setState(() => _isListening = true);
    await provider.speechService.startListening(
      onResult: (text) {
        setState(() {
          _destinationController.text = text;
        });
      },
    );
  }

  void _stopListening() async {
    final provider = context.read<AppProvider>();
    await provider.speechService.stopListening();
    setState(() => _isListening = false);
  }

  void _startNavigation() {
    if (_destinationController.text.isNotEmpty) {
      context.read<AppProvider>().startNavigation(_destinationController.text);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NavigationScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WatchOut')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Semantics(
              label: "Destination Input Field",
              child: TextField(
                controller: _destinationController,
                decoration: const InputDecoration(
                  labelText: 'Where to?',
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(fontSize: 24),
              ),
            ),
            const SizedBox(height: 30),
            GestureDetector(
              onLongPress: _startListening,
              onLongPressUp: _stopListening,
              child: Semantics(
                label: "Hold to speak destination",
                button: true,
                child: Container(
                  width: double.infinity,
                  height: 100,
                  decoration: BoxDecoration(
                    color: _isListening ? Colors.red : Colors.blue,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text("Hold to Speak", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 30),
            Semantics(
              label: "Start Navigation Button",
              button: true,
              child: SizedBox(
                width: double.infinity,
                height: 80,
                child: ElevatedButton(
                  onPressed: _startNavigation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text(
                    'GO',
                    style: TextStyle(fontSize: 32, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
