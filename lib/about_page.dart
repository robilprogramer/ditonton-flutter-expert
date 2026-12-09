import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key, this.analytics = const NoopAnalyticsService()});

  /// Used by the debug-only button that verifies the Crashlytics setup.
  final AnalyticsService analytics;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Container(
                  color: prussianBlue,
                  child: Center(
                    child: Image.asset(
                      'assets/circle-g.png',
                      package: 'core',
                      width: 128,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  color: mikadoYellow,
                  child: Column(
                    children: [
                      const Text(
                        'Ditonton merupakan sebuah aplikasi katalog film yang '
                        'dikembangkan oleh Dicoding Indonesia sebagai contoh '
                        'proyek aplikasi untuk kelas Menjadi Flutter Developer '
                        'Expert.',
                        style: TextStyle(color: Colors.black87, fontSize: 16),
                        textAlign: TextAlign.justify,
                      ),
                      if (!kReleaseMode) ...[
                        const Spacer(),
                        OutlinedButton.icon(
                          onPressed: analytics.testCrash,
                          icon: const Icon(Icons.bug_report_outlined),
                          label: const Text('Test Crashlytics'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black87,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          SafeArea(
            child: IconButton(
              tooltip: 'Back',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
            ),
          ),
        ],
      ),
    );
  }
}
