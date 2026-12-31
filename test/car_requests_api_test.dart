import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/car_requests.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/cairo_time.dart';
import 'package:vip_app/l10n/gen/app_localizations.dart';
import 'package:vip_app/screens/car_request_screen.dart';

/// The car request API (/api/car-requests/me) as the app sends and reads it:
/// Cairo times go out as UTC, UTC comes back as Cairo time.
void main() {
  group('Cairo time', () {
    test('is UTC+2 in winter', () {
      expect(
        fromCairo(DateTime(2027, 1, 26, 12)),
        DateTime.utc(2027, 1, 26, 10),
      );
      expect(toCairo(DateTime.utc(2027, 1, 26, 10)), DateTime(2027, 1, 26, 12));
    });

    test('is UTC+3 in summer', () {
      expect(fromCairo(DateTime(2027, 7, 1, 12)), DateTime.utc(2027, 7, 1, 9));
      expect(toCairo(DateTime.utc(2027, 7, 1, 9)), DateTime(2027, 7, 1, 12));
    });

    test('reads a time sent without a zone as UTC', () {
      expect(parseUtc('2027-01-26T10:00:00'), DateTime.utc(2027, 1, 26, 10));
      expect(parseUtc('2027-01-26T10:00:00Z'), DateTime.utc(2027, 1, 26, 10));
      expect(parseUtc(null), isNull);
    });
  });

  test('a new request waits while another is open', () {
    CarRequest r(String n, CarRequestStatus s) => CarRequest(
      number: n,
      destination: 'x',
      mapsLink: 'x',
      day: DateTime(2027),
      start: const DayTime(9, 0),
      createdAt: DateTime(2027),
      status: s,
    );
    expect(
      openCarRequest([
        r('1', CarRequestStatus.closed),
        r('2', CarRequestStatus.rejected),
        r('3', CarRequestStatus.cancelled),
      ]),
      isNull,
    );
    expect(
      openCarRequest([
        r('1', CarRequestStatus.closed),
        r('2', CarRequestStatus.underReview),
      ])?.number,
      '2',
    );
  });

  group('API service', () {
    late HttpServer server;
    late List<(String, String, Object?)> calls;
    late Object? listItems;
    late Map<String, dynamic>? createError;
    String? photoAuth;

    Map<String, dynamic> approved() => {
      'id': 7,
      'requestNumber': 'CR-2027-000007',
      'destination': 'فندق الماسة',
      'destinationMapUrl': 'https://maps.app.goo.gl/x',
      // Sent without a zone, as EF often does: still UTC.
      'startAt': '2027-01-26T10:00:00',
      'endAt': '2027-01-26T11:30:00Z',
      'guestNotes': 'مطار',
      'statusCode': 'Approved',
      'operationsReply': 'تم التخصيص',
      'carId': 2,
      'carPlateLetters': 'أ ب ج',
      'carPlateNumbers': '1234',
      'carModel': 'Camry',
      'vehicleBrandName': 'تويوتا',
      'driverId': 10,
      'driverName': 'سائق',
      'driverPhoneNumber': '+201000000003',
      'etaAt': '2027-01-26T09:45:00Z',
      'createdAt': '2027-01-25T08:00:00Z',
    };

    setUp(() async {
      HttpOverrides.global = null;
      calls = [];
      createError = null;
      listItems = [
        {
          ...approved(),
          'id': 3,
          'requestNumber': 'CR-2027-000003',
          'statusCode': 'Closed',
          'createdAt': '2027-01-20T08:00:00Z',
        },
        approved(),
      ];
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
      server.listen((req) async {
        final raw = await utf8.decodeStream(req);
        final body = raw.isEmpty ? null : jsonDecode(raw);
        calls.add((req.method, req.uri.toString(), body));
        if (req.uri.path == '/api/car-requests/me/7/driver-photo') {
          photoAuth = req.headers.value('authorization');
          req.response.add([1, 2, 3]);
          await req.response.close();
          return;
        }
        var code = 200;
        Map<String, dynamic> envelope;
        switch (req.uri.path) {
          case '/api/auth/login':
            envelope = {
              'status': 'success',
              'data': {'accessToken': 'a', 'refreshToken': 'r'},
            };
          case '/api/auth/me':
            envelope = {
              'status': 'success',
              'data': {
                'roles': ['Guest'],
              },
            };
          case '/api/guests/me':
            envelope = {
              'status': 'success',
              'data': {'id': 1, 'fullName': 'ضيف', 'userName': 'guest'},
            };
          case '/api/car-requests/me' when req.method == 'GET':
            envelope = {
              'status': 'success',
              'data': {'items': listItems, 'totalCount': 2},
            };
          case '/api/car-requests/me':
            if (createError != null) {
              code = 400;
              envelope = createError!;
            } else {
              envelope = {
                'status': 'success',
                'data': {...approved(), 'statusCode': 'Pending', 'carId': null},
              };
            }
          case '/api/car-requests/me/7/cancel':
            envelope = {
              'status': 'success',
              'data': {...approved(), 'statusCode': 'Cancelled'},
            };
          default:
            code = 404;
            envelope = {'status': 'error', 'message': 'not found'};
        }
        req.response.statusCode = code;
        req.response.write(jsonEncode(envelope));
        await req.response.close();
      });
      await ApiClient.signIn('guest', 'pw');
    });

    tearDown(() async {
      Session.clear();
      await server.close(force: true);
    });

    test('sends Cairo times as UTC', () async {
      final service = ApiCarRequestService(now: () => DateTime(2027, 1, 26, 9));
      final r = await service.submit(
        const CarRequestDraft(
          destination: ' فندق الماسة ',
          mapsLink: 'https://maps.app.goo.gl/x',
          start: DayTime(12, 0),
          end: DayTime(13, 30),
        ),
      );
      final (method, path, body) = calls.last;
      expect(method, 'POST');
      expect(path, '/api/car-requests/me');
      expect(body, {
        'destination': 'فندق الماسة',
        'destinationMapUrl': 'https://maps.app.goo.gl/x',
        'startAt': '2027-01-26T10:00:00.000Z',
        'endAt': '2027-01-26T11:30:00.000Z',
      });
      expect(r.status, CarRequestStatus.pending);
      expect(r.car, isNull);
    });

    test('reads requests as Cairo time, newest first', () async {
      final list = await ApiCarRequestService().myRequests();
      expect(calls.last.$2, contains('/api/car-requests/me?pageNumber=1'));
      expect(list.map((r) => r.number), ['CR-2027-000007', 'CR-2027-000003']);

      final r = list.first;
      expect(r.id, 7);
      expect(r.status, CarRequestStatus.approved);
      expect(r.day, DateTime(2027, 1, 26));
      expect(r.start, const DayTime(12, 0));
      expect(r.end, const DayTime(13, 30));
      expect(r.eta, const DayTime(11, 45));
      expect(r.notes, 'مطار');
      expect(r.opsReply, 'تم التخصيص');
      expect(r.car?.plateNumbers, '1234');
      expect(r.car?.model, 'Camry');
      expect(r.car?.brandAr, 'تويوتا');
      expect(r.car?.driverNameAr, 'سائق');
      expect(r.car?.driverPhone, '+201000000003');
      expect(list.last.status, CarRequestStatus.closed);
    });

    test('cancels by the server id', () async {
      final service = ApiCarRequestService();
      final r = (await service.myRequests()).first;
      final cancelled = await service.cancel(r);
      expect(calls.last.$1, 'POST');
      expect(calls.last.$2, '/api/car-requests/me/7/cancel');
      expect(cancelled.status, CarRequestStatus.cancelled);
    });

    test("shows the server's reason when a request is refused", () async {
      // As the server sends it: a fixed code, then the Arabic reason.
      createError = {
        'status': 'error',
        'message': 'فشل إنشاء طلب السيارة.',
        'errors': [
          'OpenRequestExists',
          'يوجد بالفعل طلب سيارة مفتوح لهذا الضيف.',
        ],
      };
      await expectLater(
        ApiCarRequestService(now: () => DateTime(2027, 1, 26, 9)).submit(
          const CarRequestDraft(
            destination: 'x',
            mapsLink: 'https://maps.app.goo.gl/x',
            start: DayTime(12, 0),
          ),
        ),
        throwsA(
          isA<ApiException>()
              .having(
                (e) => e.message,
                'message',
                'يوجد بالفعل طلب سيارة مفتوح لهذا الضيف.',
              )
              .having((e) => e.codes, 'codes', ['OpenRequestExists']),
        ),
      );
    });

    test('a code before the reason is read, and never shown', () async {
      const reason = 'طلب النقل: لا يمكن حفظ هذه البيانات.';
      for (final body in [
        {
          'code': 'ReturnTimeExceeded',
          'errors': ['ReturnTimeExceeded: $reason'],
        },
        {
          'errors': ['ReturnTimeExceeded: $reason'],
        },
        {
          'code': 'ReturnTimeExceeded',
          'errors': [reason],
        },
      ]) {
        createError = {'status': 'error', 'message': 'فشل.', ...body};
        await expectLater(
          ApiCarRequestService(now: () => DateTime(2027, 1, 26, 9)).submit(
            const CarRequestDraft(
              destination: 'x',
              mapsLink: 'https://maps.app.goo.gl/x',
              start: DayTime(12, 0),
            ),
          ),
          throwsA(
            isA<ApiException>()
                .having((e) => e.message, 'message', reason)
                .having((e) => e.codes, 'codes', ['ReturnTimeExceeded']),
          ),
        );
      }
    });

    test(
      'loads the driver photo with the token, on this server only',
      () async {
        final bytes = await ApiClient.getBytes(
          '/api/car-requests/me/7/driver-photo',
        );
        expect(bytes, [1, 2, 3]);
        expect(photoAuth, 'Bearer a');

        final same = await ApiClient.getBytes(
          '${ApiConfig.baseUrl}/api/car-requests/me/7/driver-photo',
        );
        expect(same, [1, 2, 3]);

        final before = calls.length;
        await expectLater(
          ApiClient.getBytes('https://example.com/photo.jpg'),
          throwsA(isA<ApiException>()),
        );
        expect(calls.length, before);
      },
    );
  });

  group('send errors', () {
    Future<AppLocalizations> l10n(String code) =>
        AppLocalizations.delegate.load(Locale(code));

    test('says a server code in the app language', () async {
      for (final lang in ['ar', 'en']) {
        final l = await l10n(lang);
        String say(List<String> codes) => carRequestSendError(
          l,
          ApiException('يوجد بالفعل طلب', statusCode: 400, codes: codes),
        );
        expect(say(['OpenRequestExists']), l.carReqErrOpenExists);
        expect(say(['StartAtInPast']), l.carReqErrStartPast);
        expect(say(['ReturnTimeExceeded']), l.carReqErrAfterReturn);
        expect(say(['InvalidDestinationMapUrl']), l.carReqErrMapsInvalid);
        expect(say(['DestinationTooLong']), l.carReqErrDestinationLong);
        expect(say(['GuestNotesTooLong']), l.carReqErrNotesLong);
        expect(
          say(['SUPPORT_REQUEST_CUTOVER_NOT_READY']),
          l.carReqErrNotReady,
        );
        // An unknown code falls back to the server's reason.
        expect(say(['SomethingNew']), 'يوجد بالفعل طلب');
        expect(carRequestSendError(l, StateError('x')), l.carReqErrSend);
      }
    });
  });
}
