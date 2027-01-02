import 'package:flutter/foundation.dart';

import '../app/cairo_time.dart';
import 'api_client.dart';
import 'program.dart';
import 'session.dart';

/// One entry of the guest's inbox. The server writes the text.
@immutable
class InboxNotification {
  const InboxNotification({
    required this.id,
    required this.title,
    required this.body,
    this.type = '',
    this.entityName = '',
    this.entityId,
    this.isRead = false,
    this.createdAt,
  });

  factory InboxNotification.fromJson(Map<String, dynamic> j) {
    String s(String key) => j[key] is String ? (j[key] as String).trim() : '';
    final created = parseUtc(j['createdAt']);
    return InboxNotification(
      id: (j['id'] as num).toInt(),
      title: s('title'),
      body: s('body'),
      type: s('type'),
      entityName: s('entityName'),
      entityId: (j['entityId'] as num?)?.toInt(),
      isRead: j['isRead'] == true,
      createdAt: created == null ? null : toCairo(created),
    );
  }

  final int id;
  final String title;
  final String body;

  /// What happened, `CarDriverChanged` or a support rule code such as `T03`.
  final String type;

  /// What it is about: `SupportRequest`, `Car`, `CarRequest`,
  /// `GuestTravelRecord`, `GuestAccommodation`, `ProgramEvent`,
  /// `ProgramParticipation`, `Seat` or `Companion`.
  final String entityName;
  final int? entityId;
  final bool isRead;

  /// Cairo time.
  final DateTime? createdAt;

  /// The support request to open, or null when it is about something else.
  int? get supportRequestId => entityName == 'SupportRequest' ? entityId : null;

  bool get isCar => entityName == 'Car' || entityName == 'CarRequest';

  /// The program event to open, or null when it is about something else.
  ProgramRef? get program => ProgramRef.of(entityName, entityId);

  NoticeTopic? get topic => NoticeTopic.of(type, entityName);

  InboxNotification read() => InboxNotification(
    id: id,
    title: title,
    body: body,
    type: type,
    entityName: entityName,
    entityId: entityId,
    isRead: true,
    createdAt: createdAt,
  );
}

/// A part of the app that has one screen, opened by the notifications about it.
enum NoticeTopic {
  trip,
  stay,
  seat;

  /// From the `type` and `entityName` of an inbox entry or a push.
  static NoticeTopic? of(String type, String entityName) {
    if (entityName == 'GuestAccommodation' || type == 'CompanionStayChanged') {
      return stay;
    }
    if (entityName == 'Seat') return seat;
    // Who meets the guest at the airport is about the guest, not the flight.
    // All else about a companion, sent to them alone, is on their trip page.
    if (entityName == 'GuestTravelRecord' ||
        entityName == 'Companion' ||
        type == 'ReceptionOfficerAssigned') {
      return trip;
    }
    return null;
  }
}

typedef NotificationPage = ({List<InboxNotification> items, bool hasMore});

/// The guest's inbox (`/api/notifications`).
abstract class NotificationService {
  /// Tests put a fake here.
  static NotificationService instance = ApiNotificationService();

  /// How many are unread, for the dot on the home bell.
  static final unread = ValueNotifier<int>(0);

  /// Page [number], from 1, newest first.
  Future<NotificationPage> page(int number);

  /// Loads [unread].
  Future<void> loadUnread();
  Future<void> markRead(int id);
  Future<void> markAllRead();
}

class ApiNotificationService implements NotificationService {
  static const _root = '/api/notifications';
  static const _pageSize = 30;

  /// Counts the loads of the unread number: a late answer never replaces a
  /// newer one.
  static int _load = 0;

  @override
  Future<NotificationPage> page(int number) async {
    final data = await ApiClient.get(
      '$_root?pageNumber=$number&pageSize=$_pageSize',
    );
    final items = data['items'];
    final total = data['totalCount'];
    return (
      items: [
        if (items is List)
          for (final j in items.whereType<Map<String, dynamic>>())
            if (j['id'] is num) InboxNotification.fromJson(j),
      ],
      hasMore: total is num && number * _pageSize < total,
    );
  }

  @override
  Future<void> loadUnread() async {
    final load = ++_load;
    final count = (await ApiClient.get('$_root/unread-count'))['count'];
    if (load != _load || !Session.isSignedIn || count is! num) return;
    NotificationService.unread.value = count.toInt();
  }

  @override
  Future<void> markRead(int id) async {
    await ApiClient.post('$_root/$id/read');
    await loadUnread();
  }

  @override
  Future<void> markAllRead() async {
    await ApiClient.post('$_root/read-all');
    await loadUnread();
  }
}
