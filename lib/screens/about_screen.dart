
import 'package:material_ui/material_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      appBar: AppBar(
        title: const Text(
          'About Docket',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF315C85),
          ),
        ),
        backgroundColor: const Color(0xFFF8FAFD),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xFF315C85),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 25),

            _HoverEffect(
              child: Container(
                height: 110,
                width: 110,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEAF7),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.checklist_rounded,
                  color: Color(0xFF315C85),
                  size: 65,
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Docket',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF315C85),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'A Cross-Platform To-Do List and Deadline Tracking Application',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: Color(0xFF52677C),
              ),
            ),

            const SizedBox(height: 30),

            _HoverEffect(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFEDF1F6),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'About the Application',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF315C85),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Docket helps users organize their tasks, set priorities, track deadlines, and monitor task completion. It is designed with offline-first local storage so users can manage their tasks without an internet connection.',
                      textAlign: TextAlign.justify,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.7,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            _HoverEffect(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F0FA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFF315C85),
                      size: 28,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Version 1.0.0',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF315C85),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Developed by the NTC Student Development Team',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF52677C),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}

class _HoverEffect extends StatefulWidget {
  final Widget child;

  const _HoverEffect({
    required this.child,
  });

  @override
  State<_HoverEffect> createState() => _HoverEffectState();
}

class _HoverEffectState extends State<_HoverEffect> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          isHovered = false;
        });
      },
      child: AnimatedScale(
        scale: isHovered ? 1.015 : 1.0,
        duration: const Duration(milliseconds: 180),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: const Color(0xFF315C85).withValues(alpha: 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
