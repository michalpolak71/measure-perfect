import 'package:flutter/material.dart';
import '../models/measurement.dart';
import 'gps_measure_screen.dart';
import 'room_calculator_screen.dart';
import 'pipe_calculator_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Measurement> _history = [];

  Future<void> _openScreen(Widget screen) async {
    final result = await Navigator.of(context).push<Measurement>(
      MaterialPageRoute(builder: (_) => screen),
    );
    if (result != null) {
      setState(() => _history.insert(0, result));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Zapisano: ${result.formattedResult}'),
            backgroundColor: const Color(0xFF1B5E20),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  IconData _iconFor(MeasurementType type) {
    switch (type) {
      case MeasurementType.gpsDistance: return Icons.my_location;
      case MeasurementType.room: return Icons.meeting_room;
      case MeasurementType.pipeRound: return Icons.circle_outlined;
      case MeasurementType.ductRect: return Icons.crop_square;
    }
  }

  Color _colorFor(MeasurementType type) {
    switch (type) {
      case MeasurementType.gpsDistance: return const Color(0xFF1565C0);
      case MeasurementType.room: return const Color(0xFF2E7D32);
      case MeasurementType.pipeRound: return const Color(0xFFE65100);
      case MeasurementType.ductRect: return const Color(0xFFE65100);
    }
  }

  String _labelFor(MeasurementType type) {
    switch (type) {
      case MeasurementType.gpsDistance: return 'GPS';
      case MeasurementType.room: return 'Pomieszczenie';
      case MeasurementType.pipeRound: return 'Rura okragla';
      case MeasurementType.ductRect: return 'Kanal prostokatny';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF1B5E20),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('MeasurePerfect', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Narzedzia', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 12),
                  _ToolCard(
                    icon: Icons.my_location,
                    title: 'GPS Measure',
                    subtitle: 'Zmierz odleglosc miedzy dwoma punktami GPS',
                    color: const Color(0xFF1565C0),
                    onTap: () => _openScreen(const GpsMeasureScreen()),
                  ),
                  const SizedBox(height: 10),
                  _ToolCard(
                    icon: Icons.meeting_room,
                    title: 'Pomieszczenie',
                    subtitle: 'Kubatura, powierzchnia, dobor klimatyzacji',
                    color: const Color(0xFF2E7D32),
                    onTap: () => _openScreen(const RoomCalculatorScreen()),
                  ),
                  const SizedBox(height: 10),
                  _ToolCard(
                    icon: Icons.plumbing,
                    title: 'Rury i Kanaly',
                    subtitle: 'Okragle i prostokatne — m2, m.b., izolacja',
                    color: const Color(0xFFE65100),
                    onTap: () => _openScreen(const PipeCalculatorScreen()),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.history, size: 20, color: Colors.grey),
                      const SizedBox(width: 8),
                      const Text('Historia', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
                      const Spacer(),
                      if (_history.isNotEmpty)
                        TextButton(
                          onPressed: () => setState(() => _history.clear()),
                          child: const Text('Wyczysc', style: TextStyle(color: Colors.red, fontSize: 13)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_history.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.history, size: 64, color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    Text('Brak zapisanych pomiarow', style: TextStyle(fontSize: 16, color: Colors.grey.shade400)),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final m = _history[index];
                  return Dismissible(
                    key: Key(m.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => setState(() => _history.removeAt(index)),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _colorFor(m.type).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(_iconFor(m.type), color: _colorFor(m.type)),
                        ),
                        title: Text(_labelFor(m.type), style: const TextStyle(fontSize: 13, color: Colors.grey)),
                        subtitle: Text(m.formattedResult, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                        trailing: Text(m.formattedDate, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ),
                    ),
                  );
                },
                childCount: _history.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ToolCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}