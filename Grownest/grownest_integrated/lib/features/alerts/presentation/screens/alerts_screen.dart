import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/alerts_notifier.dart';
import '../../domain/entities/alert.dart';
import 'alimentation_alert_screen.dart';
import 'perte_details_screen.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  final Set<int> _selected   = {};
  bool           _selectMode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(alertsNotifierProvider.notifier).init();
    });
  }

  // ── Config par type ────────────────────────────────────────
  _AlertConfig _configFor(AlertEntity alert) {
    if (alert.isMortality) {
      return _AlertConfig(
        icon:     Icons.warning_amber_rounded,
        color:    Colors.red,
        subtitle: '${alert.lot} • ${alert.date}',
        badge:    'Mortalité',
      );
    } else if (alert.isAlimentation) {
      return _AlertConfig(
        icon:     Icons.fastfood_outlined,
        color:    Colors.orange,
        subtitle: '${alert.food ?? ''} • ${alert.lot} • ${alert.date}',
        badge:    'Alimentation',
      );
    } else if (alert.isVaccin) {
      return _AlertConfig(
        icon:     Icons.vaccines,
        color:    Colors.green,
        subtitle: '${alert.vaccinName ?? ''} J${alert.scheduledDay ?? ''} • ${alert.lot} • ${alert.date}',
        badge:    'Vaccin',
      );
    }
    return _AlertConfig(
      icon:     Icons.notifications_outlined,
      color:    Colors.grey,
      subtitle: alert.lot,
      badge:    alert.type,
    );
  }

  @override
  Widget build(BuildContext context) {
    final alertsState = ref.watch(alertsNotifierProvider);

    if (alertsState.isLoading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    final alerts = alertsState.data ?? [];

    return Scaffold(
      appBar: AppBar(
        title: _selectMode
            ? Text('${_selected.length} sélectionné(s)')
            : const Text('Alertes'),
        backgroundColor: _selectMode ? Colors.red[700] : Colors.red,
        actions: [
          if (_selectMode) ...[
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Supprimer',
              onPressed: () async {
                final items = _selected.toList()
                  ..sort((a, b) => b.compareTo(a));
                for (final i in items) {
                  if (i >= 0 && i < alerts.length) {
                    await ref
                        .read(alertsNotifierProvider.notifier)
                        .removeAt(i);
                  }
                }
                if (!mounted) return;
                setState(() {
                  _selected.clear();
                  _selectMode = false;
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () =>
                  setState(() {
                    _selected.clear();
                    _selectMode = false;
                  }),
            ),
          ],
        ],
      ),
      body: alerts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined,
                      size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  Text('Aucune alerte',
                      style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600])),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(
                  vertical: 8, horizontal: 12),
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final alert      = alerts[index];
                final cfg        = _configFor(alert);
                final isSelected = _selected.contains(index);

                return GestureDetector(
                  onLongPress: () => setState(() {
                    _selectMode = true;
                    _selected.add(index);
                  }),
                  onTap: () {
                    if (_selectMode) {
                      setState(() {
                        isSelected
                            ? _selected.remove(index)
                            : _selected.add(index);
                        if (_selected.isEmpty) _selectMode = false;
                      });
                      return;
                    }
                    // Navigation par type
                    if (alert.isMortality) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  PerteDetailsScreen(perte: alert)));
                    } else if (alert.isAlimentation) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  AlimentationAlertDetailsScreen(
                                      alert: alert)));
                    }
                    // vaccin: pas de détail supplémentaire (info complète visible)
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? cfg.color.withValues(alpha: 0.12)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: isSelected
                              ? cfg.color
                              : Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3)),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      leading: CircleAvatar(
                        backgroundColor:
                            cfg.color.withValues(alpha: 0.15),
                        child: Icon(cfg.icon,
                            color: cfg.color, size: 22),
                      ),
                      title: Row(children: [
                        Expanded(
                          child: Text(
                            alert.reason,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: cfg.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            cfg.badge,
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: cfg.color),
                          ),
                        ),
                      ]),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(cfg.subtitle,
                            style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54)),
                      ),
                      trailing: alert.isVaccin
                          ? null
                          : const Icon(Icons.arrow_forward_ios,
                              size: 14, color: Colors.black38),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _AlertConfig {
  final IconData icon;
  final Color    color;
  final String   subtitle;
  final String   badge;
  const _AlertConfig({
    required this.icon,
    required this.color,
    required this.subtitle,
    required this.badge,
  });
}
