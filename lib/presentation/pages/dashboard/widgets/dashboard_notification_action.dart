import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../blocs/notification/notification_bloc.dart';

class DashboardNotificationAction extends StatefulWidget {
  const DashboardNotificationAction({super.key});

  @override
  State<DashboardNotificationAction> createState() =>
      _DashboardNotificationActionState();
}

class _DashboardNotificationActionState
    extends State<DashboardNotificationAction> with WidgetsBindingObserver {
  Timer? _refreshTimer;
  bool _isAppResumed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<NotificationBloc>().state;
      if (state is NotificationInitial || state is NotificationError) {
        _refreshNotifications();
      }
    });
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _refreshNotifications(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppResumed = state == AppLifecycleState.resumed;
    if (_isAppResumed) _refreshNotifications();
  }

  void _refreshNotifications() {
    if (!mounted ||
        !_isAppResumed ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final bloc = context.read<NotificationBloc>();
    if (bloc.state is! NotificationLoading) {
      bloc.add(LoadNotifications());
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        final unreadCount = state is NotificationLoaded ? state.unreadCount : 0;
        return Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(
                Icons.notifications_outlined,
                color: Colors.black87,
              ),
              tooltip: 'Notifications',
              onPressed: () async {
                await Navigator.pushNamed(context, AppRoutes.notifications);
                if (mounted) _refreshNotifications();
              },
            ),
            if (unreadCount > 0)
              Positioned(
                top: 5,
                right: 5,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    unreadCount > 99 ? '99+' : '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
