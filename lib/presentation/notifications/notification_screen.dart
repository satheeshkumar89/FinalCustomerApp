import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import '../../../logic/bloc/notification/notification_bloc.dart';
import '../../../data/models/notification/notification_model.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(LoadNotificationsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: CustomAppBar(
        variant: CustomAppBarVariant.standard,
        title: "Notifications",
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              // Implementation for Mark All as Read
              // Assuming a repository/bloc event exists or can be easily added
            },
            icon: Icon(Icons.done_all, size: 20, color: colorScheme.primary),
            tooltip: 'Mark all as read',
          ),
        ],
      ),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, state) {
          if (state is NotificationLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is NotificationError) {
            return Center(child: Text(state.message));
          }

          if (state is NotificationLoaded) {
            final notifications = state.notifications;
            if (notifications.isEmpty) {
              return _buildEmptyState(theme);
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<NotificationBloc>().add(LoadNotificationsEvent());
              },
              child: ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return _buildNotificationItem(notification, theme);
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildNotificationItem(NotificationModel item, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final isUnread = !item.isRead;

    return InkWell(
      onTap: () {
        context
            .read<NotificationBloc>()
            .add(MarkNotificationAsReadEvent(item.id));
        if (item.orderId != null) {
          Navigator.pushNamed(
            context,
            AppRoutes.orderDetails,
            arguments: {'orderId': item.orderId},
          );
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.8.h),
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnread
                ? colorScheme.primary.withValues(alpha: 0.2)
                : colorScheme.outline.withValues(alpha: 0.05),
            width: isUnread ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: _getIconColor(item.notificationType)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: CustomIconWidget(
                    iconName: _getIconName(item.notificationType),
                    color: _getIconColor(item.notificationType),
                    size: 22,
                  ),
                ),
                if (isUnread)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: colorScheme.surface, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: theme.textTheme.titleSmall!.copyWith(
                            fontWeight:
                                isUnread ? FontWeight.bold : FontWeight.w600,
                            color: isUnread
                                ? colorScheme.onSurface
                                : colorScheme.onSurface.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      Text(
                        _formatTime(item.createdAt),
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 9.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.8.h),
                  Text(
                    item.message,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: isUnread
                          ? colorScheme.onSurface.withValues(alpha: 0.9)
                          : colorScheme.onSurfaceVariant,
                      height: 1.4,
                      fontSize: 10.5.sp,
                    ),
                  ),
                  if (item.orderId != null) ...[
                    SizedBox(height: 1.5.h),
                    Row(
                      children: [
                        Text(
                          'Track Order',
                          style: theme.textTheme.labelMedium!.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 1.w),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 10,
                          color: colorScheme.primary,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: CustomIconWidget(
              iconName: 'notifications_none',
              color: theme.colorScheme.onSurfaceVariant,
              size: 48,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            "No notifications yet",
            style: theme.textTheme.titleMedium,
          ),
          SizedBox(height: 1.h),
          Text(
            "We'll notify you when something important happens",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _getIconName(String type) {
    switch (type) {
      case 'new_order':
      case 'order_placed':
        return 'shopping_bag';
      case 'order_update':
      case 'order_status':
        return 'local_shipping';
      case 'verification_update':
        return 'verified';
      case 'offer':
      case 'promotion':
        return 'local_offer';
      default:
        return 'notifications';
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'order_update':
        return Colors.green;
      case 'new_order':
        return Colors.orange;
      case 'order_rejected':
      case 'cancelled':
        return Colors.red;
      case 'offer':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return DateFormat('dd MMM').format(date);
    }
  }
}
