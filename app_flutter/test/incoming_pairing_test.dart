import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/linux/linux_getter_adapter.dart';
import 'package:upgradeall/shared/pairing_permissions.dart';

final _local = '01' * 32;
final _peer = '02' * 32;

Map<String, Object?> _notice(String id, {int ms = 45000}) => {
  'remaining_ms': ms,
  'pairing': {
    'pairing_id': id,
    'address': '127.0.0.1:49152',
    'peer_id': '6b7f65f1-d448-44dc-9d14-648efc275752',
    'local_fingerprint': _local,
    'peer_fingerprint': _peer,
    'permissions': ['inventory'],
    'available': ['inventory', 'control'],
  },
};

class _Local extends FakeGetterAdapter implements IncomingPairingClient {
  final changes = StreamController<Map<String, Object?>>.broadcast();
  final decisions = <Map<String, Object?>>[];
  int loads = 0;

  @override
  Stream<Map<String, Object?>> incomingPairings() => changes.stream;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const {},
  ]) async {
    expect(method, 'local.settings');
    if (params['action'] == 'peer_list') {
      loads++;
      return {'legacy_imported': true, 'peers': []};
    }
    expect(params['action'], 'peer_decide');
    decisions.add(params);
    if (!params.containsKey('permissions')) {
      throw const GetterRpcException(code: -32013, message: 'cancelled');
    }
    if (params['pairing_id'] == 'already-claimed') {
      throw const GetterRpcException(code: -32014, message: 'expired');
    }
    return {'paired': true};
  }
}

void main() {
  test(
    'Linux watches the local core, discarding a partial line on EOF',
    () async {
      final dir = await Directory.systemTemp.createTemp('incoming-');
      addTearDown(() => dir.delete(recursive: true));
      final endpoint = InternetAddress(
        '${dir.path}/upgradeall.sock',
        type: InternetAddressType.unix,
      );
      final server = await ServerSocket.bind(endpoint, 0);
      addTearDown(server.close);
      final client = LinuxGetterAdapter(directory: dir.path);
      final connected = server.first;
      final events = StreamIterator(client.incomingPairings());
      addTearDown(events.cancel);
      final first = events.moveNext();
      final socket = await connected.timeout(const Duration(seconds: 3));
      addTearDown(socket.destroy);
      final line = await socket
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .first;
      expect(jsonDecode(line), {
        'jsonrpc': '2.0',
        'method': 'core.bridge',
        'params': {'method': 'watchPeerReviews', 'args': {}},
      });
      final message = jsonEncode({
        'jsonrpc': '2.0',
        'method': 'peer.review',
        'params': _notice('one'),
      });
      socket.write(message.substring(0, 12));
      await socket.flush();
      socket.writeln(message.substring(12));
      expect(await first, isTrue);
      expect(events.current, _notice('one'));
      socket.write(message);
      await socket.close();
      expect(
        await events.moveNext().timeout(const Duration(seconds: 3)),
        isTrue,
      );
      expect(events.current, isEmpty);
    },
    skip: !Platform.isLinux,
  );

  test(
    'idle Linux watch reconnects after the core misses the first retry',
    () async {
      final dir = await Directory.systemTemp.createTemp('review-restart-');
      addTearDown(() => dir.delete(recursive: true));
      final endpoint = InternetAddress(
        '${dir.path}/upgradeall.sock',
        type: InternetAddressType.unix,
      );
      final original = await ServerSocket.bind(endpoint, 0);
      final client = LinuxGetterAdapter(directory: dir.path);
      final events = StreamIterator(client.incomingPairings());
      addTearDown(events.cancel);
      Future<void> publish(ServerSocket server, String id) async {
        final socket = await server.first.timeout(const Duration(seconds: 5));
        addTearDown(socket.destroy);
        await socket.first;
        socket.writeln(
          jsonEncode({
            'jsonrpc': '2.0',
            'method': 'peer.review',
            'params': _notice(id),
          }),
        );
        await socket.flush();
        await socket.close();
      }

      final first = events.moveNext();
      await publish(original, 'before');
      expect(await first, isTrue);
      expect(events.current, _notice('before'));
      expect(await events.moveNext(), isTrue);
      expect(events.current, isEmpty);
      await original.close();
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      final restored = await ServerSocket.bind(endpoint, 0);
      addTearDown(restored.close);
      final after = events.moveNext();
      await publish(restored, 'after');
      expect(await after, isTrue);
      expect(events.current, _notice('after'));
    },
    skip: !Platform.isLinux,
  );

  Future<_Local> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(560, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final getter = _Local();
    addTearDown(getter.changes.close);
    await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: null));
    await tester.pumpAndSettle();
    return getter;
  }

  testWidgets(
    'idle local review requires an explicit fingerprint check and a separate decision',
    (tester) async {
      final rpc = await start(tester);
      final loads = rpc.loads;
      rpc.changes.add(_notice('first'));
      await tester.pumpAndSettle();
      expect(find.text(_local), findsOneWidget);
      expect(find.text(_peer), findsOneWidget);
      final submit = find.byKey(AppKeys.pairingContinue);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.tap(find.byKey(AppKeys.pairingVerified));
      await tester.tap(find.byKey(AppKeys.pairingPermission('inventory')));
      await tester.pumpAndSettle();
      rpc.changes.add(_notice('first'));
      await tester.pumpAndSettle();
      expect(rpc.decisions, isEmpty);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(rpc.decisions, [
        {
          'action': 'peer_decide',
          'pairing_id': 'first',
          'peer_fingerprint': _peer,
          'permissions': [],
        },
      ]);
      expect(rpc.loads, loads + 1);
      rpc.changes.add(_notice('first'));
      await tester.pumpAndSettle();
      expect(submit, findsNothing);
      rpc.changes.add(_notice('second'));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.tap(
        find.descendant(
          of: find.byType(PairingPermissionsDialog),
          matching: find.text('Cancel'),
        ),
      );
      await tester.pumpAndSettle();
      expect(rpc.decisions.last, {
        'action': 'peer_decide',
        'pairing_id': 'second',
      });
      expect(rpc.loads, loads + 1);
    },
  );

  testWidgets(
    'a one-sided pairing needs a fresh check and keeps the displayed grant',
    (tester) async {
      final rpc = await start(tester);
      final event = _notice('review-again');
      (event['pairing'] as Map<String, Object?>)['recheck'] = true;
      rpc.changes.add(event);
      await tester.pumpAndSettle();
      expect(find.textContaining('Pairing records differ'), findsOneWidget);
      final submit = find.byKey(AppKeys.pairingContinue);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(AppKeys.pairingPermission('inventory')),
            )
            .value,
        isTrue,
      );
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(AppKeys.pairingPermission('control')),
            )
            .value,
        isFalse,
      );
      expect(rpc.decisions, isEmpty);
      await tester.tap(find.byKey(AppKeys.pairingVerified));
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(rpc.decisions.single['permissions'], ['inventory']);
      expect(rpc.decisions.single.containsKey('recheck'), isFalse);
    },
  );

  group('Android fingerprint scan', () {
    const channel = MethodChannel('net.xzos.upgradeall/pairing_scan');
    final scan = find.text('Scan QR code');
    final submit = find.byKey(AppKeys.pairingContinue);
    final verified = find.byKey(AppKeys.pairingVerified);
    final android = TargetPlatformVariant.only(TargetPlatform.android);

    testWidgets('only a tap scans and a match never grants access', (
      tester,
    ) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call);
        return _peer;
      });
      final rpc = await start(tester);
      rpc.changes.add(_notice('scan'));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
      await tester.tap(scan);
      await tester.pumpAndSettle();
      expect(calls.single.method, 'scan');
      expect(find.textContaining('Peer fingerprint matches'), findsOneWidget);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      expect(rpc.decisions, isEmpty);
      await tester.tap(verified);
      await tester.tap(find.byKey(AppKeys.pairingPermission('control')));
      await tester.pumpAndSettle();
      expect(rpc.decisions, isEmpty);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(rpc.decisions.single, {
        'action': 'peer_decide',
        'pairing_id': 'scan',
        'peer_fingerprint': _peer,
        'permissions': ['inventory', 'control'],
      });
    }, variant: android);

    testWidgets(
      'wrong, invalid and unavailable scans clear verification but allow manual review',
      (tester) async {
        final replies = <String?>[
          _local,
          'https://invalid.example/$_peer',
          null,
        ];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async {
            if (replies.isEmpty) throw PlatformException(code: 'camera_denied');
            return replies.removeAt(0);
          },
        );
        final rpc = await start(tester);
        rpc.changes.add(_notice('manual'));
        await tester.pumpAndSettle();
        for (var i = 0; i < 4; i++) {
          await tester.tap(verified);
          await tester.pumpAndSettle();
          await tester.tap(scan);
          await tester.pumpAndSettle();
          expect(
            find.textContaining(i < 2 ? 'does not match' : 'Check manually'),
            findsOneWidget,
          );
          expect(find.textContaining('invalid.example'), findsNothing);
          expect(tester.widget<FilledButton>(submit).onPressed, isNull);
          expect(rpc.decisions, isEmpty);
        }
        await tester.tap(verified);
        await tester.pumpAndSettle();
        await tester.tap(submit);
        await tester.pumpAndSettle();
        expect(rpc.decisions.single['pairing_id'], 'manual');
      },
      variant: android,
    );

    testWidgets('withdrawal closes the scanner and ignores its late match', (
      tester,
    ) async {
      final result = Completer<String>();
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call);
        return call.method == 'scan' ? result.future : null;
      });
      final rpc = await start(tester);
      rpc.changes.add(_notice('old'));
      await tester.pumpAndSettle();
      await tester.tap(scan);
      await tester.pumpAndSettle();
      expect(tester.widget<CheckboxListTile>(verified).onChanged, isNull);
      rpc.changes.add(_notice('new'));
      await tester.pumpAndSettle();
      expect(calls.map((c) => c.method), ['scan', 'cancel']);
      expect(calls.last.arguments, calls.first.arguments);
      result.complete(_peer);
      await tester.pumpAndSettle();
      expect(find.textContaining('Peer fingerprint matches'), findsNothing);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      expect(rpc.decisions, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
    }, variant: android);
  });

  testWidgets('a late answer is unconfirmed and never retried', (tester) async {
    final rpc = await start(tester);
    final loads = rpc.loads;
    rpc.changes.add(_notice('already-claimed'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.pairingVerified));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.pairingContinue));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pairing was not confirmed'), findsOneWidget);
    rpc.changes.add(_notice('already-claimed'));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.pairingContinue), findsNothing);
    expect(rpc.decisions, hasLength(1));
    expect(rpc.loads, loads);
  });

  testWidgets('withdrawal removes only the owned review route', (tester) async {
    final rpc = await start(tester);
    rpc.changes.add(_notice('covered'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byKey(AppKeys.pairingContinue));
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => const AlertDialog(title: Text('Another dialog')),
      ),
    );
    await tester.pumpAndSettle();
    rpc.changes.add({});
    await tester.pumpAndSettle();
    expect(find.text('Another dialog'), findsOneWidget);
    expect(
      find.byKey(AppKeys.pairingContinue, skipOffstage: false),
      findsNothing,
    );
    expect(rpc.decisions, isEmpty);
  });

  testWidgets(
    'claimed, superseded and expired prompts disappear without sending a decision',
    (tester) async {
      final rpc = await start(tester);
      final submit = find.byKey(AppKeys.pairingContinue);
      rpc.changes.add(_notice('initial'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.pairingVerified));
      await tester.pumpAndSettle();
      rpc.changes.add(_notice('replacement'));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      rpc.changes.add({});
      await tester.pumpAndSettle();
      expect(submit, findsNothing);
      rpc.changes.add(_notice('expired', ms: 0));
      await tester.pumpAndSettle();
      expect(submit, findsNothing);
      rpc.changes.add(_notice('short', ms: 2500));
      await tester.pumpAndSettle();
      expect(submit, findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(submit, findsNothing);
      expect(rpc.decisions, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(rpc.changes.hasListener, isFalse);
    },
  );
}
