import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/measurement.dart';
import '../models/hvac_calculator.dart';

class PipeCalculatorScreen extends StatefulWidget {
  const PipeCalculatorScreen({super.key});

  @override
  State<PipeCalculatorScreen> createState() => _PipeCalculatorScreenState();
}

class _PipeCalculatorScreenState extends State<PipeCalculatorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Round pipe
  final _diameterCtrl = TextEditingController();
  final _pipeLengthCtrl = TextEditingController();
  final _pipeInsulCtrl = TextEditingController(text: '0');
  Map<String, dynamic>? _pipeResult;

  // Rectangular duct
  final _ductWidthCtrl = TextEditingController();
  final _ductHeightCtrl = TextEditingController();
  final _ductLengthCtrl = TextEditingController();
  final _ductInsulCtrl = TextEditingController(text: '0');
  Map<String, dynamic>? _ductResult;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _diameterCtrl.dispose();
    _pipeLengthCtrl.dispose();
    _pipeInsulCtrl.dispose();
    _ductWidthCtrl.dispose();
    _ductHeightCtrl.dispose();
    _ductLengthCtrl.dispose();
    _ductInsulCtrl.dispose();
    super.dispose();
  }

  double? _parse(TextEditingController ctrl) {
    final v = double.tryParse(ctrl.text.replaceAll(',', '.'));
    return (v != null && v > 0) ? v : null;
  }

  void _calculatePipe() {
    final d = _parse(_diameterCtrl);
    final l = _parse(_pipeLengthCtrl);
    final ins = double.tryParse(_pipeInsulCtrl.text.replaceAll(',', '.')) ?? 0;

    if (d == null || l == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wpisz srednice i dlugosc'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _pipeResult = HvacCalculator.calculatePipeRound(diameter: d, length: l, insulationThickness: ins);
    });
  }

  void _calculateDuct() {
    final w = _parse(_ductWidthCtrl);
    final h = _parse(_ductHeightCtrl);
    final l = _parse(_ductLengthCtrl);
    final ins = double.tryParse(_ductInsulCtrl.text.replaceAll(',', '.')) ?? 0;

    if (w == null || h == null || l == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wpisz szerokosc, wysokosc i dlugosc'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _ductResult = HvacCalculator.calculateDuctRect(widthMm: w, heightMm: h, length: l, insulationThickness: ins);
    });
  }

  void _savePipe() {
    if (_pipeResult == null) return;
    Navigator.of(context).pop(Measurement(type: MeasurementType.pipeRound, data: _pipeResult!));
  }

  void _saveDuct() {
    if (_ductResult == null) return;
    Navigator.of(context).pop(Measurement(type: MeasurementType.ductRect, data: _ductResult!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Rury i Kanaly', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFE65100),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(icon: Icon(Icons.circle_outlined), text: 'Okragle'),
            Tab(icon: Icon(Icons.crop_square), text: 'Prostokatne'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildRoundTab(),
          _buildRectTab(),
        ],
      ),
    );
  }

  Widget _buildRoundTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rura okragla', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                _InputField(controller: _diameterCtrl, label: 'Srednica (mm)', icon: Icons.circle_outlined),
                const SizedBox(height: 14),
                _InputField(controller: _pipeLengthCtrl, label: 'Dlugosc (m)', icon: Icons.straighten),
                const SizedBox(height: 14),
                _InputField(controller: _pipeInsulCtrl, label: 'Izolacja grubosc (mm)', icon: Icons.layers),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _calculatePipe,
                    icon: const Icon(Icons.calculate),
                    label: const Text('Oblicz', style: TextStyle(fontSize: 18)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE65100),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_pipeResult != null) ...[
            const SizedBox(height: 20),
            _ResultsCard(
              mainLabel: 'POWIERZCHNIA',
              mainValue: '${(_pipeResult!['surfaceArea'] as double).toStringAsFixed(2)} m\u00B2',
              rows: [
                _ResultData('Metry biezace', '${(_pipeResult!['linearMeters'] as double).toStringAsFixed(2)} m.b.'),
                _ResultData('Obwod', '${((_pipeResult!['circumference'] as double) * 1000).toStringAsFixed(0)} mm'),
                _ResultData('Przekroj', '${((_pipeResult!['crossSectionArea'] as double) * 10000).toStringAsFixed(1)} cm\u00B2'),
                if ((_pipeResult!['insulationThickness'] as double) > 0) ...[
                  _ResultData('Pow. z izolacja', '${(_pipeResult!['insulationSurfaceArea'] as double).toStringAsFixed(2)} m\u00B2'),
                  _ResultData('Objetosc izolacji', '${(_pipeResult!['insulationVolume'] as double).toStringAsFixed(4)} m\u00B3'),
                ],
              ],
              color: const Color(0xFFE65100),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _savePipe,
                icon: const Icon(Icons.save),
                label: const Text('Zapisz', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRectTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kanal prostokatny', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                _InputField(controller: _ductWidthCtrl, label: 'Szerokosc (mm)', icon: Icons.swap_horiz),
                const SizedBox(height: 14),
                _InputField(controller: _ductHeightCtrl, label: 'Wysokosc (mm)', icon: Icons.swap_vert),
                const SizedBox(height: 14),
                _InputField(controller: _ductLengthCtrl, label: 'Dlugosc (m)', icon: Icons.straighten),
                const SizedBox(height: 14),
                _InputField(controller: _ductInsulCtrl, label: 'Izolacja grubosc (mm)', icon: Icons.layers),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _calculateDuct,
                    icon: const Icon(Icons.calculate),
                    label: const Text('Oblicz', style: TextStyle(fontSize: 18)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE65100),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_ductResult != null) ...[
            const SizedBox(height: 20),
            _ResultsCard(
              mainLabel: 'POWIERZCHNIA',
              mainValue: '${(_ductResult!['surfaceArea'] as double).toStringAsFixed(2)} m\u00B2',
              rows: [
                _ResultData('Metry biezace', '${(_ductResult!['linearMeters'] as double).toStringAsFixed(2)} m.b.'),
                _ResultData('Obwod', '${((_ductResult!['perimeter'] as double) * 1000).toStringAsFixed(0)} mm'),
                _ResultData('Przekroj', '${((_ductResult!['crossSectionArea'] as double) * 10000).toStringAsFixed(1)} cm\u00B2'),
                _ResultData('Srednica rownowazna', '${((_ductResult!['equivalentDiameter'] as double) * 1000).toStringAsFixed(0)} mm'),
                if ((_ductResult!['insulationThickness'] as double) > 0) ...[
                  _ResultData('Pow. z izolacja', '${(_ductResult!['insulationSurfaceArea'] as double).toStringAsFixed(2)} m\u00B2'),
                  _ResultData('Objetosc izolacji', '${(_ductResult!['insulationVolume'] as double).toStringAsFixed(4)} m\u00B3'),
                ],
              ],
              color: const Color(0xFFE65100),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveDuct,
                icon: const Icon(Icons.save),
                label: const Text('Zapisz', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  const _InputField({required this.controller, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFE65100)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE65100), width: 2),
        ),
      ),
    );
  }
}

class _ResultData {
  final String label;
  final String value;
  const _ResultData(this.label, this.value);
}

class _ResultsCard extends StatelessWidget {
  final String mainLabel;
  final String mainValue;
  final List<_ResultData> rows;
  final Color color;
  const _ResultsCard({required this.mainLabel, required this.mainValue, required this.rows, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(mainLabel, style: const TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 2)),
              const SizedBox(height: 4),
              Text(mainValue, style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: rows.map((r) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(r.label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  Text(r.value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                ],
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }
}