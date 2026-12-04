import 'package:flutter/material.dart';
import 'package:rolling_number/rolling_number.dart';

void main() => runApp(const RollingNumberExampleApp());

class RollingNumberExampleApp extends StatefulWidget {
  const RollingNumberExampleApp({super.key});

  @override
  State<RollingNumberExampleApp> createState() =>
      _RollingNumberExampleAppState();
}

class _RollingNumberExampleAppState extends State<RollingNumberExampleApp> {
  static const _samples = [
    '12,450.00 ر.ي',
    '12,780.50 ر.ي',
    '9,999.95 ر.ي',
    '10,000.00 ر.ي',
    '١٢٬٤٥٠٫٧٥ ر.ي',
    '۱۲٬۴۵۰٫۷۵ ر.ي',
  ];

  var _sampleIndex = 0;
  var _enabled = true;

  @override
  Widget build(BuildContext context) {
    return RollingNumberScope(
      config: RollingNumberConfig(
        enabled: _enabled,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      ),
      child: MaterialApp(
        title: 'Rolling Number',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F766E),
          ),
        ),
        home: Scaffold(
          appBar: AppBar(title: const Text('Rolling Number')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Odometer-style digit animation',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 28,
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: RollingNumber(
                              value: _samples[_sampleIndex],
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () {
                        setState(() {
                          _sampleIndex = (_sampleIndex + 1) % _samples.length;
                        });
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Change value'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () {
                        setState(() => _enabled = !_enabled);
                      },
                      child: Text(
                        _enabled ? 'Disable animation' : 'Enable animation',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'The host supplies the formatted string. The package '
                      'does not calculate or reformat its value.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
