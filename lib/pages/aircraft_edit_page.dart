import 'package:material_ui/material_ui.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/aircraft.dart';
import '../models/performance_point.dart';
import '../services/hive_service.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/performance_point_editor.dart';

class AircraftEditPage extends StatefulWidget {
  final String aircraftId;
  const AircraftEditPage({super.key, required this.aircraftId});

  @override
  State<AircraftEditPage> createState() => _AircraftEditPageState();
}

class _AircraftEditPageState extends State<AircraftEditPage> {
  late TextEditingController regCtrl;
  late TextEditingController nameCtrl;
  late TextEditingController mtowCtrl;
  late TextEditingController grassPenaltyCtrl;

  late TextEditingController hwToCtrl;
  late TextEditingController twToCtrl;
  late TextEditingController hwLdCtrl;
  late TextEditingController twLdCtrl;
  late TextEditingController slopeToCtrl;
  late TextEditingController slopeLdCtrl;

  @override
  void initState() {
    super.initState();
    final a = HiveService.aircraftBox().get(widget.aircraftId)!;
    regCtrl = TextEditingController(text: a.registration);
    nameCtrl = TextEditingController(text: a.name);
    mtowCtrl = TextEditingController(text: a.mtowKg.toString());
    // Unset values show as empty, not 0: saving a shown 0 would mean "no penalty" / "no correction"
    grassPenaltyCtrl = TextEditingController(text: _shown(a.grassPenaltyPercentIfNoGrassData));

    hwToCtrl = TextEditingController(text: _shown(a.correctionFactors.headwindTakeoffPercentPerKt));
    twToCtrl = TextEditingController(text: _shown(a.correctionFactors.tailwindTakeoffPercentPerKt));
    hwLdCtrl = TextEditingController(text: _shown(a.correctionFactors.headwindLandingPercentPerKt));
    twLdCtrl = TextEditingController(text: _shown(a.correctionFactors.tailwindLandingPercentPerKt));
    slopeToCtrl = TextEditingController(text: _shown(a.correctionFactors.slopeTakeoffPercentPerPercent));
    slopeLdCtrl = TextEditingController(text: _shown(a.correctionFactors.slopeLandingPercentPerPercent));
  }

  /// Text for a penalty or correction field: empty when not set (null or 0).
  static String _shown(double? v) => (v == null || v == 0) ? '' : v.toString();

  @override
  void dispose() {
    regCtrl.dispose(); nameCtrl.dispose(); mtowCtrl.dispose(); grassPenaltyCtrl.dispose();
    hwToCtrl.dispose(); twToCtrl.dispose(); hwLdCtrl.dispose(); twLdCtrl.dispose(); slopeToCtrl.dispose(); slopeLdCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final box = HiveService.aircraftBox();
    final a = box.get(widget.aircraftId)!;
    a.registration = regCtrl.text.trim();
    a.name = nameCtrl.text.trim();
    a.mtowKg = double.tryParse(mtowCtrl.text.trim()) ?? a.mtowKg;
    a.grassPenaltyPercentIfNoGrassData = double.tryParse(grassPenaltyCtrl.text.trim());

    a.correctionFactors.headwindTakeoffPercentPerKt = double.tryParse(hwToCtrl.text.trim()) ?? 0.0;
    a.correctionFactors.tailwindTakeoffPercentPerKt = double.tryParse(twToCtrl.text.trim()) ?? 0.0;
    a.correctionFactors.headwindLandingPercentPerKt = double.tryParse(hwLdCtrl.text.trim()) ?? 0.0;
    a.correctionFactors.tailwindLandingPercentPerKt = double.tryParse(twLdCtrl.text.trim()) ?? 0.0;
    a.correctionFactors.slopeTakeoffPercentPerPercent = double.tryParse(slopeToCtrl.text.trim()) ?? 0.0;
    a.correctionFactors.slopeLandingPercentPerPercent = double.tryParse(slopeLdCtrl.text.trim()) ?? 0.0;

    await a.save();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
    }
  }

  Future<void> _delete() async {
    final a = HiveService.aircraftBox().get(widget.aircraftId)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Aircraft'),
        content: Text('Delete ${a.registration} — ${a.name} and all its performance data?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;
    if (confirm) {
      await HiveService.deleteAircraft(widget.aircraftId);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = HiveService.aircraftBox();
    final a = box.get(widget.aircraftId)!;
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit ${a.registration}'),
        actions: [
          IconButton(onPressed: _save, icon: const Icon(Icons.save)),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(keys: [widget.aircraftId]),
        builder: (context, Box<Aircraft> b, _) {
          final ac = b.get(widget.aircraftId)!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                LabeledTextField(label: 'Registration', controller: regCtrl),
                LabeledTextField(label: 'Name', controller: nameCtrl),
                LabeledTextField(label: 'MTOW (kg)', controller: mtowCtrl, keyboardType: TextInputType.number),
                LabeledTextField(label: 'Grass Penalty % (if no grass data)', controller: grassPenaltyCtrl, keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                const Text('Correction Factors (percent per unit)', style: TextStyle(fontWeight: FontWeight.bold)),
                const Text(
                  'From the POH. Empty or 0 = not set: a tailwind, an uphill takeoff, a downhill landing '
                  'or grass without grass data then gives an error instead of a distance.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 4),
                Row(children: [
                  Expanded(child: LabeledTextField(label: 'Headwind TO %/kt', controller: hwToCtrl, keyboardType: TextInputType.number)),
                  const SizedBox(width: 8),
                  Expanded(child: LabeledTextField(label: 'Tailwind TO %/kt', controller: twToCtrl, keyboardType: TextInputType.number)),
                ]),
                Row(children: [
                  Expanded(child: LabeledTextField(label: 'Headwind LDG %/kt', controller: hwLdCtrl, keyboardType: TextInputType.number)),
                  const SizedBox(width: 8),
                  Expanded(child: LabeledTextField(label: 'Tailwind LDG %/kt', controller: twLdCtrl, keyboardType: TextInputType.number)),
                ]),
                Row(children: [
                  Expanded(child: LabeledTextField(label: 'Slope TO %/%', controller: slopeToCtrl, keyboardType: TextInputType.number)),
                  const SizedBox(width: 8),
                  Expanded(child: LabeledTextField(label: 'Slope LDG %/%', controller: slopeLdCtrl, keyboardType: TextInputType.number)),
                ]),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.save),
                        label: const Text('Save Changes'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: _delete,
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text('Delete', style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(),
                Row(
                  children: [
                    const Text('Performance Points', style: TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () async {
                        final p = await showDialog<PerformancePoint>(
                          context: context,
                          builder: (ctx) => PerformancePointEditor(),
                        );
                        if (p != null) {
                          ac.points.add(p);
                          await ac.save();
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Point'),
                    ),
                  ],
                ),
                if (ac.points.isEmpty)
                  const Text('No performance points yet. Add points from POH (pressure altitude & OAT grid).')
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: ac.points.length,
                    itemBuilder: (ctx, i) {
                      final p = ac.points[i];
                      return Card(
                        child: ListTile(
                          title: Text('${p.runwayType} • W ${p.weightKg.toStringAsFixed(0)} kg • PA ${p.pressureAltitudeFt.toStringAsFixed(0)} ft • OAT ${p.oatC.toStringAsFixed(0)} °C'),
                          subtitle: Text('TO: GR ${_dist(p.takeoffGroundRollM)} / O50 ${_dist(p.takeoffOver50M)} • LDG: GR ${_dist(p.landingGroundRollM)} / O50 ${_dist(p.landingOver50M)}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () async {
                              ac.points.removeAt(i);
                              await ac.save();
                            },
                          ),
                          onTap: () async {
                            final edited = await showDialog<PerformancePoint>(
                              context: context,
                              builder: (ctx) => PerformancePointEditor(existing: p),
                            );
                            if (edited != null) {
                              ac.points[i] = edited;
                              await ac.save();
                            }
                          },
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _dist(double? m) => m == null ? '—' : '${m.toStringAsFixed(0)} m';
}
