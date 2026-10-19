import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const FractalTreeApp());
}

class FractalTreeApp extends StatelessWidget {
  const FractalTreeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fractal Tree Studio',
      theme: ThemeData.dark(useMaterial3: true),
      home: const FractalTreeScreen(),
    );
  }
}

class FractalTreeScreen extends StatefulWidget {
  const FractalTreeScreen({super.key});

  @override
  State<FractalTreeScreen> createState() => _FractalTreeScreenState();
}

class _FractalTreeScreenState extends State<FractalTreeScreen> {
  double _branchAngleDeg = 26.0;
  int _recursionDepth = 9;
  double _lengthRatio = 0.74;
  double _windOffsetDeg = 0.0;
  int _paletteIndex = 0;

  final List<(String, Color, Color)> _palettes = const [
    ('Sakura Glow', Color(0xFF8D6E63), Color(0xFFFF80AB)),
    ('Cyber Neon', Color(0xFF00B0FF), Color(0xFF00E676)),
    ('Autumn Gold', Color(0xFF6D4C41), Color(0xFFFFAB00)),
    ('Arctic Ice', Color(0xFF546E7A), Color(0xFF84FFFF)),
  ];

  void _randomizeTree() {
    final rng = Random();
    setState(() {
      _branchAngleDeg = 14.0 + rng.nextDouble() * 34.0;
      _lengthRatio = 0.66 + rng.nextDouble() * 0.14;
      _windOffsetDeg = (rng.nextDouble() - 0.5) * 18.0;
      _paletteIndex = rng.nextInt(_palettes.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final activePalette = _palettes[_paletteIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF070A11),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Fractal Tree Studio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _randomizeTree,
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Randomize Geometry',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 6,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0C101B),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: activePalette.$3.withValues(alpha: 0.3),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CustomPaint(
                  painter: _FractalTreePainter(
                    branchAngleRad: _branchAngleDeg * pi / 180,
                    windOffsetRad: _windOffsetDeg * pi / 180,
                    maxDepth: _recursionDepth,
                    lengthRatio: _lengthRatio,
                    trunkColor: activePalette.$2,
                    leafColor: activePalette.$3,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
              child: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_palettes.length, (i) {
                        final p = _palettes[i];
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(p.$1),
                            selected: _paletteIndex == i,
                            onSelected: (_) =>
                                setState(() => _paletteIndex = i),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _sliderRow(
                    'Branch Angle',
                    '${_branchAngleDeg.round()}°',
                    _branchAngleDeg,
                    10,
                    55,
                    (v) => setState(() => _branchAngleDeg = v),
                    activePalette.$3,
                  ),
                  _sliderRow(
                    'Recursion Depth',
                    '$_recursionDepth',
                    _recursionDepth.toDouble(),
                    4,
                    11,
                    (v) => setState(() => _recursionDepth = v.round()),
                    activePalette.$3,
                  ),
                  _sliderRow(
                    'Branch Ratio',
                    _lengthRatio.toStringAsFixed(2),
                    _lengthRatio,
                    0.58,
                    0.82,
                    (v) => setState(() => _lengthRatio = v),
                    activePalette.$3,
                  ),
                  _sliderRow(
                    'Wind Lean',
                    '${_windOffsetDeg.round()}°',
                    _windOffsetDeg,
                    -20,
                    20,
                    (v) => setState(() => _windOffsetDeg = v),
                    activePalette.$3,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sliderRow(
    String label,
    String valueText,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
    Color accent,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            activeColor: accent,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 42,
          child: Text(
            valueText,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _FractalTreePainter extends CustomPainter {
  final double branchAngleRad;
  final double windOffsetRad;
  final int maxDepth;
  final double lengthRatio;
  final Color trunkColor;
  final Color leafColor;

  _FractalTreePainter({
    required this.branchAngleRad,
    required this.windOffsetRad,
    required this.maxDepth,
    required this.lengthRatio,
    required this.trunkColor,
    required this.leafColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(size.width / 2, size.height * 0.93);
    final initialLength = size.height * 0.22;
    _drawBranch(canvas, start, initialLength, -pi / 2, maxDepth);
  }

  void _drawBranch(
    Canvas canvas,
    Offset start,
    double length,
    double angle,
    int depth,
  ) {
    if (depth <= 0 || length < 1.5) return;

    final end = Offset(
      start.dx + length * cos(angle),
      start.dy + length * sin(angle),
    );

    final t = 1.0 - (depth / maxDepth);
    final branchColor = Color.lerp(trunkColor, leafColor, t) ?? leafColor;

    final paint = Paint()
      ..color = branchColor
      ..strokeWidth = (depth * 0.85).clamp(1.0, 9.0)
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(start, end, paint);

    if (depth == 1) {
      canvas.drawCircle(
        end,
        2.6,
        Paint()..color = leafColor.withValues(alpha: 0.85),
      );
    }

    final nextLen = length * lengthRatio;
    _drawBranch(
      canvas,
      end,
      nextLen,
      angle - branchAngleRad + windOffsetRad,
      depth - 1,
    );
    _drawBranch(
      canvas,
      end,
      nextLen,
      angle + branchAngleRad + windOffsetRad,
      depth - 1,
    );
  }

  @override
  bool shouldRepaint(covariant _FractalTreePainter oldDelegate) => true;
}
