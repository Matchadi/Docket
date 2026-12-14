
import 'package:material_ui/material_ui.dart';
import '../database/task_database.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      await TaskDatabase.instance.getAllTasks();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEAF7),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.checklist_rounded,
                  color: Color(0xFF315C85),
                  size: 70,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'Docket',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF315C85),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Organize your tasks, manage your deadlines.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Color(0xFF52677C),
                ),
              ),
              const SizedBox(height: 40),
              if (!_hasError) ...[
                const SizedBox(
                  height: 28,
                  width: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Color(0xFF8EB5D8),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Preparing your tasks...',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
              ] else ...[
                const Text(
                  'Unable to load your tasks.',
                  style: TextStyle(
                    color: Color(0xFF9B514C),
                  ),
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _hasError = false;
                    });
                    _loadTasks();
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
