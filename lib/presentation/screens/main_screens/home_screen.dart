import 'dart:async';

import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/models/notification_models.dart';
import 'package:callerapp_frontend/presentation/widgets/home/home_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/presentation/models/call_models.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/profile_screen.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/agenda_screen.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/prospects_screen.dart';
import 'package:callerapp_frontend/services/notification_service.dart';
import 'package:callerapp_frontend/services/prospect_assignment_controller.dart';
import 'package:callerapp_frontend/services/outbox_service.dart';
import 'package:callerapp_frontend/data/local/pending_operations_store.dart';
import 'package:callerapp_frontend/presentation/models/sync_models.dart';
import 'package:callerapp_frontend/presentation/widgets/sync_conflicts_sheet.dart';
import 'package:callerapp_frontend/presentation/widgets/sync_pending_sheet.dart';
import 'package:callerapp_frontend/presentation/widgets/sync_status_indicator.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/call_registration_bar.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_call_result_sheet.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/prospect_detail_screen.dart';
import 'package:callerapp_frontend/services/call_session_controller.dart';
import 'package:go_router/go_router.dart';

import 'package:callerapp_frontend/presentation/widgets/navigation_bar_widget.dart';
import 'package:callerapp_frontend/presentation/widgets/app_bottom_sheet.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';

class HomeScreen extends StatefulWidget {
  static const name = 'home-screen';

  const HomeScreen({super.key, this.loadActivities, this.loadProspects});
  final Future<List<AgendaActivity>> Function()? loadActivities;
  final Future<List<ProspectRecord>> Function()? loadProspects;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _selectedDestination = 0;
  bool _wasSyncing = false;
  int _seenRevision = 0;
  final AgendaController _agendaController = AgendaController();
  final HomeDashboardController _homeDashboardController =
      HomeDashboardController();
  final ProspectsController _prospectsController = ProspectsController();
  final ProspectAssignmentController _assignmentController =
      ProspectAssignmentController();
  final CallSessionController _callSession = CallSessionController.instance;
  bool _openingCallResult = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _wasSyncing = OutboxService.instance.isSyncing;
    _seenRevision = OutboxService.instance.revision;
    OutboxService.instance.addListener(_outboxChanged);
    _callSession.addListener(_callSessionChanged);
    if (widget.loadProspects == null) _assignmentController.start();
    NotificationService.instance.pendingTarget.addListener(
      _pendingTargetChanged,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPendingTarget());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _callSession.restore();
      if (mounted && _callSession.hasStaleSession) _offerStaleCallDiscard();
      if (mounted && _callSession.activeCall != null) {
        await _detectCompletedCall();
      }
    });
  }

  void _callSessionChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _offerStaleCallDiscard() async {
    final discard = await showAppConfirmationSheet(
      context: context,
      title: 'Llamada anterior',
      message: 'La llamada guardada tiene más de 4 horas. ¿Deseas descartarla?',
      secondaryLabel: 'CONSERVAR',
      primaryLabel: 'DESCARTAR',
    );
    if (discard == true) await _callSession.discardStale();
  }

  Future<void> _finishCall() async {
    if (_openingCallResult) return;
    final active = _callSession.activeCall;
    if (active == null) return;
    _openingCallResult = true;
    if (await _callSession.isCallInProgress()) {
      _openingCallResult = false;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Termina la llamada antes de registrar el resultado.'),
        ),
      );
      return;
    }
    final logged = await _callSession.latestLog();
    if (!mounted) {
      _openingCallResult = false;
      return;
    }
    final closure = await showAppBottomSheet<ProspectCallClosure>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ProspectCallResultSheet(
        name: active.prospect.name,
        duration: logged == null
            ? _callSession.callDuration
            : Duration(seconds: logged.durationSeconds),
        durationEstimated: logged == null,
        phone: active.prospect.phone,
        startedAt: active.windowStart,
        endedAt: active.realEndedAt ?? DateTime.now(),
      ),
    );
    if (closure == null || !mounted) {
      _openingCallResult = false;
      return;
    }
    final result = await _callSession.finish(
      outcome: closure.outcome,
      consent: closure.consent,
      audio: closure.audio,
    );
    if (!mounted) {
      _openingCallResult = false;
      return;
    }
    _openingCallResult = false;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(result.message)));
    if (result.success && mounted) {
      final prospect = result.prospect ?? active.prospect;
      await context.push(
        '/prospectos/${Uri.encodeComponent(prospect.phone)}',
        extra: ProspectDetailArguments(
          prospect: prospect,
          callStarted: true,
          callSuccessful: closure.outcome.successful,
          callId: result.callId,
        ),
      );
      if (mounted) _refreshSyncedViews();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.loadProspects == null) {
      unawaited(_assignmentController.check());
      unawaited(OutboxService.instance.flush());
    }
    if (state == AppLifecycleState.resumed) {
      unawaited(_detectCompletedCall());
    }
  }

  Future<void> _detectCompletedCall() async {
    if (_openingCallResult || _callSession.activeCall == null) return;
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final resolution = await _callSession.resolveAfterDialer();
    if (!mounted || _openingCallResult || _callSession.activeCall == null) {
      return;
    }
    if (resolution == PendingCallResolution.inProgress ||
        resolution == PendingCallResolution.unverifiable) {
      return;
    }
    final completed = await _callSession.claimCompletedCall();
    if (completed && mounted) await _finishCall();
  }

  String _operationTitle(PendingOperation operation) =>
      switch (operation.kind) {
        'agenda.create' => 'CREAR ACTIVIDAD',
        'agenda.update' => 'EDITAR ACTIVIDAD',
        'agenda.complete' => 'COMPLETAR ACTIVIDAD',
        'agenda.cancel' => 'CANCELAR ACTIVIDAD',
        'agenda.delete' => 'ELIMINAR ACTIVIDAD',
        'prospect.create' => 'CREAR PROSPECTO',
        'prospect.update' => 'EDITAR PROSPECTO',
        'prospect.convert' => 'CONVERTIR EN CLIENTE',
        'prospect.follow_up' => 'REGISTRAR SEGUIMIENTO',
        'prospect.discovery' => 'GUARDAR DISCOVERY',
        _ => 'CAMBIO PENDIENTE',
      };

  Future<void> _showSyncConflicts() async {
    final outbox = OutboxService.instance;
    final conflicts = outbox.operations
        .where((operation) => operation.state == PendingOperationState.conflict)
        .toList();
    if (conflicts.isEmpty || !mounted) return;
    await showAppBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => SyncConflictsSheet(
        conflicts: [
          for (final operation in conflicts)
            SyncConflictViewData(
              id: operation.id,
              title: _operationTitle(operation),
              message:
                  operation.lastError ?? 'El servidor rechazó este cambio.',
              attemptCount: operation.attemptCount,
            ),
        ],
        onRetry: (id) async {
          await outbox.retry(
            conflicts.firstWhere((operation) => operation.id == id),
          );
          _refreshSyncedViews();
        },
        onDiscard: (id) async {
          await outbox.discard(
            conflicts.firstWhere((operation) => operation.id == id),
          );
          _refreshSyncedViews();
        },
      ),
    );
  }

  void _refreshSyncedViews() {
    _homeDashboardController.refresh();
    _agendaController.refresh();
    _prospectsController.refresh();
  }

  Future<void> _showSyncPending() async {
    final outbox = OutboxService.instance;
    final pending = outbox.operations
        .where((operation) => operation.state != PendingOperationState.conflict)
        .toList();
    if (pending.isEmpty || !mounted) return;
    await showAppBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => SyncPendingSheet(
        issues: [
          for (final operation in pending)
            SyncPendingViewData(
              id: operation.id,
              title: _operationTitle(operation),
              message:
                  operation.lastError ??
                  'En espera de conexión para sincronizar.',
              attemptCount: operation.attemptCount,
            ),
        ],
        onRetry: (_) async {
          await outbox.flush(force: true);
          _refreshSyncedViews();
        },
      ),
    );
  }

  /// Al terminar una sincronización con trabajo real, los datos de las tres
  /// pestañas pueden haber cambiado (un seguimiento crea una actividad y
  /// actualiza el prospecto), así que se refrescan una sola vez. Un vaciado
  /// sin operaciones no dispara peticiones para no encadenar sincronizaciones.
  void _outboxChanged() {
    final service = OutboxService.instance;
    final changed = service.revision != _seenRevision;
    _seenRevision = service.revision;
    final syncing = service.isSyncing;
    if (_wasSyncing && !syncing && changed && mounted) _refreshSyncedViews();
    _wasSyncing = syncing;
  }

  Widget _syncStatus() => ListenableBuilder(
    listenable: OutboxService.instance,
    builder: (context, _) {
      final outbox = OutboxService.instance;
      return SyncStatusIndicator(
        pendingCount: outbox.pendingCount,
        conflictCount: outbox.conflictCount,
        syncing: outbox.isSyncing,
        onConflicts: _showSyncConflicts,
        onPending: _showSyncPending,
      );
    },
  );

  void _pendingTargetChanged() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openPendingTarget();
    });
  }

  void _openPendingTarget() {
    final target = NotificationService.instance.takePendingTarget();
    if (target == null || !mounted) return;

    switch (target.type) {
      case NotificationTargetType.prospect:
        setState(() => _selectedDestination = 1);
        _prospectsController.openProspect(target.id);
      case NotificationTargetType.activity:
        setState(() => _selectedDestination = 2);
        unawaited(_agendaController.openActivityById(target.id));
    }
  }

  Future<void> _openNotificationActivity(AgendaActivity activity) async {
    if (activity.type == NotificationService.assignmentType &&
        activity.prospectId != null) {
      setState(() => _selectedDestination = 1);
      _prospectsController.openProspect(activity.prospectId!);
      return;
    }
    setState(() => _selectedDestination = 2);
    await _agendaController.openActivity(activity);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    OutboxService.instance.removeListener(_outboxChanged);
    _callSession.removeListener(_callSessionChanged);
    NotificationService.instance.pendingTarget.removeListener(
      _pendingTargetChanged,
    );
    _assignmentController.dispose();
    _homeDashboardController.dispose();
    _agendaController.dispose();
    _prospectsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeCall = _callSession.activeCall;
    final callVerified = activeCall?.verified == true;
    return Scaffold(
      backgroundColor: AppColors.darkCanvas,
      body: DecoratedBox(
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface),
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  if (callVerified)
                    CallRegistrationBar(
                      name: activeCall!.prospect.name,
                      onRegister: _finishCall,
                      onDiscard: () => _callSession.cancel(),
                    ),
                  Expanded(
                    child: IndexedStack(
                      index: _selectedDestination,
                      children: [
                        HomeDashboard(
                          controller: _homeDashboardController,
                          active: _selectedDestination == 0,
                          loadActivities: widget.loadActivities,
                          loadProspects: widget.loadProspects,
                          onAgenda: (date, ids, label) {
                            _agendaController.showFromHome(date, ids, label);
                            setState(() => _selectedDestination = 2);
                          },
                          onProspects: (ids, label) {
                            _prospectsController.showFromHome(ids, label);
                            setState(() => _selectedDestination = 1);
                          },
                          onActivity: _openNotificationActivity,
                          onAddProspect: () {
                            setState(() => _selectedDestination = 1);
                            _prospectsController.openNewProspect();
                          },
                          syncStatus: _syncStatus(),
                        ),
                        ProspectsScreen(
                          active: _selectedDestination == 1,
                          controller: _prospectsController,
                          loadProspects: widget.loadProspects,
                          onNotificationActivity: _openNotificationActivity,
                        ),
                        AgendaScreen(
                          active: _selectedDestination == 2,
                          controller: _agendaController,
                          loadActivities: widget.loadActivities,
                          loadProspects: widget.loadProspects,
                          onNotificationActivity: _openNotificationActivity,
                          syncStatus: _syncStatus(),
                        ),
                        ProfileScreen(
                          onNotificationActivity: _openNotificationActivity,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.x4,
              child: SafeArea(
                top: false,
                child: NavigationBarWidget(
                  destinationIndex: _selectedDestination,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedDestination = index),
                  onAddAgenda: _agendaController.openNewActivity,
                  onAddProspect: _prospectsController.openNewProspect,
                  onSearchTap: () => context.push('/buscar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
