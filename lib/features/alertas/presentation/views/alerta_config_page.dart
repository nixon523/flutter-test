import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/configuracion_alerta.dart';
import '../viewmodels/alerta_config_viewmodel.dart';

class AlertaConfigPage extends ConsumerStatefulWidget {
  const AlertaConfigPage({super.key});

  @override
  ConsumerState<AlertaConfigPage> createState() => _AlertaConfigPageState();
}

class _AlertaConfigPageState extends ConsumerState<AlertaConfigPage> {
  late TextEditingController _intervaloController;
  late TextEditingController _anticipacionController;
  bool _activado = false;
  String _intervaloUnidad = 'minutos';
  int _horaInicio = 8;
  int _horaFin = 20;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _intervaloController = TextEditingController(text: '15');
    _anticipacionController = TextEditingController(text: '2');
  }

  @override
  void dispose() {
    _intervaloController.dispose();
    _anticipacionController.dispose();
    super.dispose();
  }

  void _syncFromConfig(AlertaConfig? config) {
    if (config == null) return;
    _activado = config.activado;
    _intervaloController.text = config.intervaloValor.toString();
    _intervaloUnidad = config.intervaloUnidad;
    _anticipacionController.text = config.diasAnticipacion.toString();
    _horaInicio = config.horaInicio;
    _horaFin = config.horaFin;
  }

  void _markChanged() {
    setState(() => _hasChanges = true);
  }

  Future<void> _guardar() async {
    final config = ref.read(alertaConfigViewModelProvider).config;
    if (config == null) return;

    final intervaloValor = int.tryParse(_intervaloController.text) ?? 15;
    final diasAnticipacion = int.tryParse(_anticipacionController.text) ?? 2;

    final updated = config.copyWith(
      activado: _activado,
      intervaloValor: _intervaloUnidad == 'minutos' ? (intervaloValor < 15 ? 15 : intervaloValor) : intervaloValor,
      intervaloUnidad: _intervaloUnidad,
      diasAnticipacion: diasAnticipacion < 1 ? 1 : diasAnticipacion,
      horaInicio: _horaInicio,
      horaFin: _horaFin,
    );

    final success = await ref.read(alertaConfigViewModelProvider.notifier).saveConfig(updated);
    if (success && mounted) {
      setState(() => _hasChanges = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuración guardada')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(alertaConfigViewModelProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final colorScheme = Theme.of(context).colorScheme;

    if (state.config != null && !_hasChanges) {
      _syncFromConfig(state.config);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas y Notificaciones'),
        actions: [
          if (_hasChanges)
            TextButton.icon(
              onPressed: state.isSaving ? null : _guardar,
              icon: state.isSaving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save_outlined, size: 18),
              label: Text(state.isSaving ? 'Guardando...' : 'Guardar'),
            ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.config == null
              ? Center(
                  child: Text(
                    state.errorMessage ?? 'Error al cargar configuración',
                    style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Configuración de Alertas',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: colorScheme.onSurface),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Programa las notificaciones automáticas de mantenimiento preventivo.',
                        style: TextStyle(fontSize: 13, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500),
                      ),
                      const SizedBox(height: 24),

                      _buildCard(
                        context,
                        children: [
                          SwitchListTile(
                            title: const Text('Notificaciones automáticas', style: TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              _activado
                                  ? 'Recibirás notificaciones según la configuración'
                                  : 'Las notificaciones están desactivadas',
                              style: TextStyle(fontSize: 12, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500),
                            ),
                            value: _activado,
                            activeTrackColor: colorScheme.primary,
                            onChanged: (val) {
                              setState(() {
                                _activado = val;
                                _hasChanges = true;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      _buildCard(
                        context,
                        title: 'Intervalo de Notificación',
                        icon: Icons.timer_outlined,
                        children: [
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _intervaloController,
                                  decoration: const InputDecoration(labelText: 'Cada'),
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => _markChanged(),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: isDark ? const Color(0xFF4A4A4A) : const Color(0xFFCCCCCC)),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _intervaloUnidad,
                                    items: const [
                                      DropdownMenuItem(value: 'minutos', child: Text('Minutos')),
                                      DropdownMenuItem(value: 'horas', child: Text('Horas')),
                                      DropdownMenuItem(value: 'dias', child: Text('Días')),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _intervaloUnidad = val;
                                          _hasChanges = true;
                                        });
                                      }
                                    },
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _intervaloUnidad == 'minutos' ? 'Mínimo 15 minutos (restricción de Android)' : '',
                            style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade500 : Colors.grey.shade400),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      _buildCard(
                        context,
                        title: 'Anticipación',
                        icon: Icons.calendar_today_outlined,
                        children: [
                          const SizedBox(height: 8),
                          TextField(
                            controller: _anticipacionController,
                            decoration: const InputDecoration(
                              labelText: 'Días antes del mantenimiento',
                              helperText: 'Ej: 2 = notificar 2 días antes',
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _markChanged(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      _buildCard(
                        context,
                        title: 'Horario de Notificaciones',
                        icon: Icons.schedule_outlined,
                        children: [
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Text('Desde las '),
                              DropdownButton<int>(
                                value: _horaInicio,
                                items: List.generate(24, (i) => i).map((h) {
                                  return DropdownMenuItem(
                                    value: h,
                                    child: Text('${h.toString().padLeft(2, '0')}:00'),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _horaInicio = val;
                                      _hasChanges = true;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(width: 12),
                              const Text('hasta las '),
                              DropdownButton<int>(
                                value: _horaFin,
                                items: List.generate(24, (i) => i).map((h) {
                                  return DropdownMenuItem(
                                    value: h,
                                    child: Text('${h.toString().padLeft(2, '0')}:00'),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _horaFin = val;
                                      _hasChanges = true;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      if (!_hasChanges)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              setState(() => _hasChanges = true);
                              _guardar();
                            },
                            icon: const Icon(Icons.save_outlined, size: 18),
                            label: const Text('Guardar Configuración'),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    String? title,
    IconData? icon,
    required List<Widget> children,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE0E0E0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withAlpha(16),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(icon, size: 16, color: colorScheme.primary),
                  ),
                  const SizedBox(width: 10),
                ],
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 4),
          ],
          ...children,
        ],
      ),
    );
  }
}
