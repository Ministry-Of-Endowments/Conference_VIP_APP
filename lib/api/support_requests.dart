import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../app/cairo_time.dart';
import 'api_client.dart';
import 'car_requests.dart';
import 'notifications.dart';
import 'session.dart';

// Support requests (/api/support-requests): what a guest asks the conference
// teams for, and the conversation about it. A car request is one of them;
// /api/car-requests is a second door to the same record.

/// What the request is about; [code] is the server's name for it.
enum SupportType {
  transportation('Transportation'),
  accommodation('Accommodation'),
  reception('Reception'),
  general('GeneralSupport');

  const SupportType(this.code);

  final String code;

  static SupportType fromCode(String code) =>
      values.where((t) => t.code == code).firstOrNull ?? general;
}

enum SupportStatus {
  pending('Pending'),
  underReview('UnderReview'),
  approved('Approved'),
  inProgress('InProgress'),
  closed('Closed'),
  rejected('Rejected'),
  cancelled('Cancelled');

  const SupportStatus(this.code);

  final String code;

  /// A final request takes no more comments or files.
  bool get isFinal => this == closed || this == rejected || this == cancelled;

  /// The guest can cancel only before approval.
  bool get canCancel => this == pending || this == underReview;

  static SupportStatus fromCode(String code) =>
      values.where((s) => s.code == code).firstOrNull ?? pending;
}

/// A request in the guest's list. Times are Cairo times.
@immutable
class SupportRequest {
  const SupportRequest({
    required this.id,
    required this.number,
    required this.type,
    required this.status,
    required this.subject,
    required this.createdAt,
  });

  factory SupportRequest.fromJson(Map<String, dynamic> j) => SupportRequest(
    id: _int(j['id']) ?? 0,
    number: _text(j['requestNumber']),
    type: SupportType.fromCode(_text(j['type'])),
    status: SupportStatus.fromCode(_text(j['status'])),
    subject: _text(j['subject']),
    createdAt: _time(j['createdAt']) ?? DateTime(1970),
  );

  final int id;

  /// For example `SR-2026-000041`.
  final String number;
  final SupportType type;
  final SupportStatus status;
  final String subject;
  final DateTime createdAt;
}

/// The full request; a change to it must send back its [rowVersion].
@immutable
class SupportDetails {
  const SupportDetails({
    required this.request,
    required this.description,
    required this.rowVersion,
    required this.requesterName,
    this.byStaff = false,
    this.latestComment,
    this.carRequestId,
    this.trip,
  });

  factory SupportDetails.fromJson(Map<String, dynamic> j) {
    final comment = j['latestVisibleComment'];
    final trip = j['transportation'];
    final requester = _text(j['requesterName']);
    final creator = _int(j['createdById']);
    return SupportDetails(
      request: SupportRequest.fromJson(j),
      description: _text(j['description']),
      rowVersion: _text(j['rowVersion']),
      requesterName: requester,
      byStaff: Session.userId != null && creator != null
          ? creator != Session.userId
          : _text(j['createdByName']) != requester,
      latestComment: comment is Map<String, dynamic>
          ? SupportComment.fromJson(comment)
          : null,
      carRequestId: _int(j['publicCarRequestId']),
      trip: trip is Map<String, dynamic> ? SupportTrip.fromJson(trip) : null,
    );
  }

  final SupportRequest request;
  final String description;
  final String rowVersion;
  final String requesterName;

  /// The team opened it for the guest, so its text is not the guest's.
  final bool byStaff;
  final SupportComment? latestComment;

  /// The same record under /api/car-requests, which has the car and driver.
  final int? carRequestId;
  final SupportTrip? trip;

  /// Whether the signed-in guest wrote [c].
  bool isMine(SupportComment c) => isAuthor(c.authorId, c.authorName);

  /// Whether the account [id], called [name], is the signed-in guest's.
  bool isAuthor(int? id, String name) =>
      Session.userId != null ? id == Session.userId : name == requesterName;
}

/// The trip of a transportation request.
@immutable
class SupportTrip {
  const SupportTrip({
    required this.destination,
    required this.start,
    this.pickup = '',
    this.end,
    this.rejectionReason = '',
    this.opsReply = '',
  });

  factory SupportTrip.fromJson(Map<String, dynamic> j) => SupportTrip(
    destination: _text(j['destination']),
    pickup: _text(j['pickupLocationName']),
    start: _time(j['startAt']),
    end: _time(j['endAt']),
    rejectionReason: _text(j['rejectionReason']),
    opsReply: _text(j['operationsReply']),
  );

  final String destination;
  final String pickup;
  final DateTime? start;
  final DateTime? end;
  final String rejectionReason;
  final String opsReply;
}

@immutable
class SupportComment {
  const SupportComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
    this.authorRoles = const [],
  });

  factory SupportComment.fromJson(Map<String, dynamic> j) => SupportComment(
    id: _int(j['id']) ?? 0,
    authorId: _int(j['authorId']),
    authorName: _text(j['authorName']),
    authorRoles: _texts(j['authorRoles']),
    content: _text(j['content']),
    createdAt: _time(j['createdAt']) ?? DateTime(1970),
  );

  final int id;
  final int? authorId;
  final String authorName;

  /// Such as `HotelSupervisor`. An account may have more than one.
  final List<String> authorRoles;
  final String content;
  final DateTime createdAt;
}

@immutable
class SupportAttachment {
  const SupportAttachment({
    required this.id,
    required this.requestId,
    required this.uploadedById,
    required this.uploadedByName,
    required this.fileName,
    required this.size,
    required this.createdAt,
    this.uploadedByRoles = const [],
  });

  factory SupportAttachment.fromJson(Map<String, dynamic> j) =>
      SupportAttachment(
        id: _int(j['id']) ?? 0,
        requestId: _int(j['supportRequestId']) ?? 0,
        uploadedById: _int(j['uploadedById']),
        uploadedByName: _text(j['uploadedByName']),
        uploadedByRoles: _texts(j['uploadedByRoles']),
        fileName: _text(j['originalFileName']),
        size: _int(j['fileSizeBytes']) ?? 0,
        createdAt: _time(j['createdAt']) ?? DateTime(1970),
      );

  final int id;
  final int requestId;
  final int? uploadedById;
  final String uploadedByName;

  /// As [SupportComment.authorRoles]; empty until the server sends it.
  final List<String> uploadedByRoles;
  final String fileName;
  final int size;
  final DateTime createdAt;

  bool get isImage => !fileName.toLowerCase().endsWith('.pdf');
}

/// A step in the request's life: created, reviewed, approved, closed…
@immutable
class SupportStep {
  const SupportStep({
    required this.status,
    required this.at,
    this.isFirst = false,
    this.reason = '',
  });

  factory SupportStep.fromJson(Map<String, dynamic> j) => SupportStep(
    status: SupportStatus.fromCode(_text(j['newStatus'])),
    at: _time(j['changedAt']) ?? DateTime(1970),
    isFirst: j['previousStatus'] == null,
    reason: _text(j['reason']),
  );

  final SupportStatus status;
  final DateTime at;
  final bool isFirst;
  final String reason;
}

/// Everything the request's screen shows.
@immutable
class SupportThread {
  const SupportThread({
    required this.details,
    this.comments = const [],
    this.attachments = const [],
    this.steps = const [],
    this.car,
  });

  final SupportDetails details;
  final List<SupportComment> comments;
  final List<SupportAttachment> attachments;
  final List<SupportStep> steps;

  /// The car, driver and arrival time, once approved.
  final CarRequest? car;
}

/// A file the guest picked, not sent yet.
class SupportFile {
  SupportFile._(this.name, this.contentType, this.bytes);

  /// The server compares the content with the name's ending, and a phone may
  /// change a photo's kind while making it smaller, so the ending follows
  /// the content.
  factory SupportFile(String name, Uint8List bytes) {
    final kind = _kind(bytes);
    if (kind == null) return SupportFile._(name, null, bytes);
    final dot = name.lastIndexOf('.');
    final ending = name.substring(dot + 1).toLowerCase();
    final fits = dot > 0 && _types[ending] == _types[kind];
    final base = dot > 0 ? name.substring(0, dot) : name;
    return SupportFile._(fits ? name : '$base.$kind', _types[kind], bytes);
  }

  final String name;

  /// Null when the server does not take this kind of file.
  final String? contentType;
  final Uint8List bytes;

  /// Kept with the file, so sending it again never attaches it twice.
  final String key = newIdempotencyKey();

  static const maxBytes = 5 * 1024 * 1024;
  static const _types = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'pdf': 'application/pdf',
  };
  static List<String> get extensions => _types.keys.toList();

  bool get isTooBig => bytes.length > maxBytes;

  static String? _kind(Uint8List b) {
    bool at(int from, List<int> want) =>
        b.length >= from + want.length &&
        listEquals(b.sublist(from, from + want.length), want);
    if (at(0, [0xFF, 0xD8, 0xFF])) return 'jpg';
    if (at(0, [0x89, 0x50, 0x4E, 0x47])) return 'png';
    if (at(0, 'RIFF'.codeUnits) && at(8, 'WEBP'.codeUnits)) return 'webp';
    if (at(0, '%PDF'.codeUnits)) return 'pdf';
    return null;
  }
}

/// A random id for one thing the guest wants done.
String newIdempotencyKey() {
  final random = Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

/// The key of what the guest is sending. Sending the same thing again keeps
/// the key, so a retry after a lost answer makes no second record; changing
/// it makes a new key, as the server refuses a key used for something else.
class SendKey {
  String? _body;
  String _key = '';

  String of(Map<String, dynamic> body) {
    final text = jsonEncode(body);
    if (text != _body) {
      _body = text;
      _key = newIdempotencyKey();
    }
    return _key;
  }

  /// After it was sent: the same text again is a new message.
  void reset() => _body = null;
}

/// The guest's support requests.
abstract class SupportService {
  static SupportService instance = ApiSupportService();

  /// Moves when requests may have changed; the Support tab loads again.
  static final changes = ValueNotifier<int>(0);

  /// The types the guest can ask for, as last loaded; all until then.
  static final types = ValueNotifier<Set<SupportType>>(
    SupportType.values.toSet(),
  );

  /// Unread notifications of each request: request id → notification ids.
  static final unread = ValueNotifier<Map<int, List<int>>>(const {});

  /// Tells every view of requests, the home car card too, to load again.
  static void changed() {
    changes.value++;
    CarRequestService.changes.value++;
  }

  /// Loads [types].
  Future<void> loadTypes();

  /// The guest's requests, newest first.
  Future<List<SupportRequest>> myRequests();
  Future<SupportDetails> details(int id);
  Future<SupportThread> thread(int id);

  /// Sends a new request; [body] comes from [supportBody] or [carBody].
  Future<SupportDetails> create(Map<String, dynamic> body, String key);
  Future<void> comment(int id, Map<String, dynamic> body, String key);
  Future<void> attach(int id, SupportFile file);
  Future<Uint8List> download(SupportAttachment file);
  Future<void> cancel(SupportDetails details);

  Future<void> loadUnread();

  /// The guest opened request [id]: its notifications are read.
  Future<void> markRead(int id);
}

/// A request in the guest's own words. The server wants a subject beside the
/// text, and the guest writes only one: its first line stands for both.
Map<String, dynamic> supportBody(SupportType type, String text) {
  final t = text.trim();
  return {
    'type': type.code,
    'subject': _short(t.split('\n').first.trim(), 80),
    'description': t,
  };
}

/// A car request. [subject] names the trip, for example «سيارة إلى الفندق».
Map<String, dynamic> carBody(
  CarRequestDraft draft,
  DateTime now, {
  required String subject,
}) => {
  'type': SupportType.transportation.code,
  'subject': _short(subject, 200),
  'description': draft.notes.trim().isEmpty ? subject : draft.notes.trim(),
  ...draft.toJson(now),
};

/// Cut by whole characters, so an emoji is never split.
String _short(String s, int max) {
  if (s.length <= max) return s;
  final out = StringBuffer();
  for (final rune in s.runes) {
    final c = String.fromCharCode(rune);
    if (out.length + c.length > max - 1) break;
    out.write(c);
  }
  return '$out…';
}

class ApiSupportService implements SupportService {
  static const _root = '/api/support-requests';

  @override
  Future<void> loadTypes() async {
    final loaded = {
      for (final j in await ApiClient.getList('$_root/lookups/types'))
        if (j['isAvailableForCreation'] != false)
          ...SupportType.values.where((t) => t.code == j['code']),
    };
    if (loaded.isNotEmpty) SupportService.types.value = loaded;
  }

  @override
  Future<List<SupportRequest>> myRequests() async {
    // More than a guest sends during a conference, so one page holds all.
    final data = await ApiClient.get(
      '$_root/my-requests?pageNumber=1&pageSize=100',
    );
    final items = data['items'];
    return [
      if (items is List)
        for (final j in items.whereType<Map<String, dynamic>>())
          SupportRequest.fromJson(j),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<SupportDetails> details(int id) async =>
      SupportDetails.fromJson(await ApiClient.get('$_root/$id'));

  @override
  Future<SupportThread> thread(int id) async {
    final details = await this.details(id);
    final [comments, attachments, steps] = await Future.wait([
      for (final part in ['comments', 'attachments', 'history'])
        ApiClient.getList('$_root/$id/$part'),
    ]);
    CarRequest? car;
    final carId = details.carRequestId;
    if (details.request.status == SupportStatus.approved && carId != null) {
      try {
        car = carRequestFromJson(
          await ApiClient.get('/api/car-requests/me/$carId'),
        );
      } on ApiException {
        // The conversation still shows, without the car.
      }
    }
    // The server sends a guest nothing internal; never show it if it did.
    bool public(Map<String, dynamic> j) => j['isInternal'] != true;
    return SupportThread(
      details: details,
      comments: comments.where(public).map(SupportComment.fromJson).toList(),
      attachments: attachments
          .where(public)
          .map(SupportAttachment.fromJson)
          .toList(),
      steps: steps.map(SupportStep.fromJson).toList(),
      car: car,
    );
  }

  @override
  Future<SupportDetails> create(Map<String, dynamic> body, String key) async {
    final created = SupportDetails.fromJson(
      await ApiClient.post(_root, body, key),
    );
    SupportService.changed();
    return created;
  }

  @override
  Future<void> comment(int id, Map<String, dynamic> body, String key) async {
    await ApiClient.post('$_root/$id/comments', body, key);
    SupportService.changes.value++;
  }

  @override
  Future<void> attach(int id, SupportFile file) async {
    await ApiClient.upload(
      '$_root/$id/attachments',
      bytes: file.bytes,
      fileName: file.name,
      contentType: file.contentType!,
      fields: {'isInternal': 'false'},
      idempotencyKey: file.key,
    );
    SupportService.changes.value++;
  }

  @override
  Future<Uint8List> download(SupportAttachment file) => ApiClient.getBytes(
    '$_root/${file.requestId}/attachments/${file.id}/file',
  );

  @override
  Future<void> cancel(SupportDetails details) async {
    await ApiClient.post('$_root/${details.request.id}/cancel', {
      'rowVersion': details.rowVersion,
    });
    SupportService.changed();
  }

  @override
  Future<void> loadUnread() async {
    final data = await ApiClient.get(
      '/api/notifications?unreadOnly=true&pageNumber=1&pageSize=100',
    );
    if (!Session.isSignedIn) return;
    final items = data['items'];
    final map = <int, List<int>>{};
    if (items is List) {
      for (final j in items.whereType<Map<String, dynamic>>()) {
        final request = _int(j['entityId']);
        final id = _int(j['id']);
        if (j['entityName'] != 'SupportRequest' ||
            request == null ||
            id == null) {
          continue;
        }
        (map[request] ??= []).add(id);
      }
    }
    SupportService.unread.value = map;
  }

  @override
  Future<void> markRead(int id) async {
    // Loaded first: what brought the guest here may have just arrived.
    await loadUnread();
    final ids = SupportService.unread.value[id];
    if (ids == null) return;
    await Future.wait([
      for (final n in ids) ApiClient.post('/api/notifications/$n/read'),
    ]);
    SupportService.unread.value = {...SupportService.unread.value}..remove(id);
    await NotificationService.instance.loadUnread();
  }
}

String _text(Object? v) => v is String ? v.trim() : '';
List<String> _texts(Object? v) =>
    v is List ? [for (final t in v.whereType<String>()) t.trim()] : const [];

/// Some ids come as text, so both are read.
int? _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v');
DateTime? _time(Object? v) {
  final utc = parseUtc(v);
  return utc == null ? null : toCairo(utc);
}
