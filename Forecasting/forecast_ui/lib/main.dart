import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const WeatherHome(),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.transparent,
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: Colors.white),
          titleMedium: TextStyle(fontSize: 18, color: Colors.white70),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}

class WeatherHome extends StatefulWidget {
  const WeatherHome({super.key});

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  double _floating(double base, double phase) => base + math.sin((_ctrl.value + phase) * 2 * math.pi) * 8;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('Weather Forecast', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: Stack(
        children: [
          // Animated gradient background
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final t = _ctrl.value;
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-0.8 + 0.4 * math.cos(2 * math.pi * t), -1),
                    end: Alignment(0.8 + 0.4 * math.sin(2 * math.pi * t), 1),
                    colors: const [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
                    stops: const [0.0, 0.6, 1.0],
                  ),
                ),
              );
            },
          ),

          // decorative floating blobs
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (context, _) {
                  return Stack(
                    children: [
                      Align(
                        alignment: Alignment(-0.9 + 0.2 * math.cos(2 * math.pi * _ctrl.value), -0.7 + 0.1 * math.sin(2 * math.pi * _ctrl.value)),
                        child: _DecorBlob(size: 120, color: Colors.white24),
                      ),
                      Align(
                        alignment: Alignment(0.8 - 0.2 * math.cos(2 * math.pi * _ctrl.value), -0.3 + 0.1 * math.sin(2 * math.pi * _ctrl.value * 1.2)),
                        child: _DecorBlob(size: 90, color: Colors.white12),
                      ),
                      Align(
                        alignment: Alignment(0.3 + 0.15 * math.sin(2 * math.pi * _ctrl.value * 0.6), 0.8 - 0.12 * math.cos(2 * math.pi * _ctrl.value)),
                        child: _DecorBlob(size: 60, color: Colors.white10),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 8),

                  // Glass card: current weather
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.12)),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 30, offset: const Offset(0, 10)),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('San Francisco', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 6),
                                      Text('28°C', style: Theme.of(context).textTheme.headlineSmall),
                                      const SizedBox(height: 6),
                                      Text('Sunny • 6% chance of rain', style: Theme.of(context).textTheme.titleMedium),
                                    ],
                                  ),

                                  // Animated sun
                                  AnimatedBuilder(
                                    animation: _ctrl,
                                    builder: (context, _) {
                                      final spin = _ctrl.value * 2 * math.pi;
                                      final scale = 1.0 + 0.06 * math.sin(2 * math.pi * _ctrl.value);
                                      return Transform.rotate(
                                        angle: spin / 4,
                                        child: Transform.scale(
                                          scale: scale,
                                          child: Container(
                                            width: 96,
                                            height: 96,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: RadialGradient(
                                                colors: [Colors.yellow.shade600, Colors.orange.shade700],
                                              ),
                                              boxShadow: [
                                                BoxShadow(color: Colors.orange.withOpacity(0.25), blurRadius: 30, spreadRadius: 6),
                                              ],
                                            ),
                                            child: const Icon(Icons.wb_sunny, color: Colors.white, size: 48),
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                ],
                              ),

                              const SizedBox(height: 20),

                              // subtle hint row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _InfoChip(icon: Icons.air, label: '15 km/h'),
                                  _InfoChip(icon: Icons.opacity, label: '64%'),
                                  _InfoChip(icon: Icons.visibility, label: '9 km'),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Forecast header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('5-day Forecast', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
                      Text('Today', style: TextStyle(color: Colors.white70)),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Forecast list
                  SizedBox(
                    height: 140,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: const [
                        SizedBox(width: 4),
                        ForecastCard(day: 'Mon', icon: Icons.wb_sunny, temp: '31°'),
                        SizedBox(width: 14),
                        ForecastCard(day: 'Tue', icon: Icons.cloud, temp: '26°'),
                        SizedBox(width: 14),
                        ForecastCard(day: 'Wed', icon: Icons.beach_access, temp: '27°'),
                        SizedBox(width: 14),
                        ForecastCard(day: 'Thu', icon: Icons.umbrella, temp: '23°'),
                        SizedBox(width: 14),
                        ForecastCard(day: 'Fri', icon: Icons.wb_cloudy, temp: '25°'),
                        SizedBox(width: 8),
                      ],
                    ),
                  ),

                  
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class _DecorBlob extends StatelessWidget {
  final double size;
  final Color color;
  const _DecorBlob({required this.size, required this.color, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [color, color.withOpacity(0.4)]),
        boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 40, spreadRadius: 12)],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}

class ForecastCard extends StatelessWidget {
  final String day;
  final IconData icon;
  final String temp;

  const ForecastCard({
    super.key,
    required this.day,
    required this.icon,
    required this.temp,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          width: 110,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(day, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Icon(icon, color: Colors.amberAccent, size: 28),
              const SizedBox(height: 8),
              Text(temp, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
