/// File commentato per spiegare la logica base Flutter.
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:tabata_pulse/core/constants/app_spacing.dart';
import 'package:tabata_pulse/features/settings/data/local_settings_repository.dart';
import 'package:tabata_pulse/features/settings/domain/tabata_profile.dart';
import 'package:tabata_pulse/features/tabata/domain/tabata_phase.dart';

import 'tabata_controller.dart';

class TabataPage extends StatefulWidget {
  const TabataPage({super.key});

  @override
  State<TabataPage> createState() => _TabataPageState();
}

class _TabataPageState extends State<TabataPage> {
  final _controller = TabataController();
  final _repository = LocalSettingsRepository();

  late final TextEditingController _workController;
  late final TextEditingController _restController;
  late final TextEditingController _roundsController;
  late final TextEditingController _cyclesController;

  String? _lastExportResult;

  @override
  void initState() {
    super.initState();
    _workController = TextEditingController();
    _restController = TextEditingController();
    _roundsController = TextEditingController();
    _cyclesController = TextEditingController();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await _repository.loadProfile();
    _syncInputs(profile);
    _controller.updateProfile(profile);
  }

  void _syncInputs(TabataProfile profile) {
    _workController.text = profile.workSeconds.toString();
    _restController.text = profile.restSeconds.toString();
    _roundsController.text = profile.rounds.toString();
    _cyclesController.text = profile.cycles.toString();
  }

  Future<void> _saveProfile() async {
    final profile = TabataProfile(
      workSeconds: int.tryParse(_workController.text) ?? 20,
      restSeconds: int.tryParse(_restController.text) ?? 10,
      rounds: int.tryParse(_roundsController.text) ?? 8,
      cycles: int.tryParse(_cyclesController.text) ?? 1,
    );

    await _repository.saveProfile(profile);
    _controller.updateProfile(profile);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.settingsSaved)),
    );
  }

  Future<void> _exportCsv() async {
    final result = await _repository.exportProfileToCsv(_controller.profile);
    setState(() => _lastExportResult = result);
  }

  String _phaseLabel(AppLocalizations t, TabataPhase phase) {
    switch (phase) {
      case TabataPhase.work:
        return t.phaseWork;
      case TabataPhase.rest:
        return t.phaseRest;
      case TabataPhase.completed:
        return t.phaseCompleted;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _workController.dispose();
    _restController.dispose();
    _roundsController.dispose();
    _cyclesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const _PulseLogo(),
            const SizedBox(width: 10),
            Text(t.appTitle),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.timerTitle, style: Theme.of(context).textTheme.titleLarge),
                      AppSpacing.s12,
                      Text('${t.currentPhase}: ${_phaseLabel(t, _controller.phase)}'),
                      Text('${t.remaining}: ${_controller.remainingSeconds}s'),
                      Text('${t.round}: ${_controller.currentRound}/${_controller.profile.rounds}'),
                      Text('${t.cycle}: ${_controller.currentCycle}/${_controller.profile.cycles}'),
                      AppSpacing.s16,
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton(
                            onPressed: _controller.phase == TabataPhase.completed
                                ? _controller.reset
                                : _controller.toggle,
                            child: Text(_controller.isRunning ? t.pause : t.start),
                          ),
                          OutlinedButton(
                            onPressed: _controller.reset,
                            child: Text(t.reset),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              AppSpacing.s16,
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.customizationTitle, style: Theme.of(context).textTheme.titleLarge),
                      AppSpacing.s12,
                      _NumberField(label: t.workSeconds, controller: _workController),
                      AppSpacing.s12,
                      _NumberField(label: t.restSeconds, controller: _restController),
                      AppSpacing.s12,
                      _NumberField(label: t.rounds, controller: _roundsController),
                      AppSpacing.s12,
                      _NumberField(label: t.cycles, controller: _cyclesController),
                      AppSpacing.s16,
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton(onPressed: _saveProfile, child: Text(t.saveCustomization)),
                          OutlinedButton(onPressed: _exportCsv, child: Text(t.exportCsv)),
                        ],
                      ),
                      if (_lastExportResult != null) ...[
                        AppSpacing.s12,
                        Text('${t.exportResult}: $_lastExportResult'),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
      ),
    );
  }
}

class _PulseLogo extends StatelessWidget {
  const _PulseLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: const Text(
        'TP',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
