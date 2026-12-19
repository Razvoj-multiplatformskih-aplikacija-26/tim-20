import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:hashlib/hashlib.dart';
import 'package:postgres/postgres.dart' hide Result;
import 'package:use_cases/use_cases.dart';

import 'ticketing_store.dart';

typedef AdmissionReply = ({int status, String body, bool replayed});

AdmissionReply _problem(ProblemDto problem) =>
    (status: problem.status, body: jsonEncode(problem.toJson()), replayed: false);

AdmissionReply _accepted(Ticket ticket) {
  final entry = AdmissionTicket(id: ticket.id, code: ticket.code, status: ticket.status);
  return (status: 200, body: jsonEncode(entry.toDto().toJson()), replayed: false);
}

final class AdmissionStore {
  const AdmissionStore(this.database);

  final Pool<void> database;

  Future<AdmissionReply> submit(AdmissionScan scan, {required User actor, required String key, required Clock clock}) =>
      database.runTx((tx) async {
        final scope = {'actor': actor.id.value, 'key': key};
        // A crash releases this lock and rolls back both the effect and its reply.
        final lock = await tx.execute(
          Sql.named('SELECT pg_try_advisory_xact_lock(hashtextextended(@scope, 0))'),
          parameters: {
            'scope': jsonEncode([actor.id.value, key]),
          },
        );
        if (lock.single.first != true) {
          return _problem(
            const ProblemDto(status: 409, code: ErrorCodes.idempotencyKeyInUse, title: 'Admission in progress'),
          );
        }
        await tx.execute("DELETE FROM admission_responses WHERE created_at < now() - interval '7 days'");
        final fingerprint = sha256.string(jsonEncode([scan.ticketId.value, scan.toDto().toJson()])).hex();
        final previous = await tx.execute(
          Sql.named(
            'SELECT fingerprint, status, body FROM admission_responses WHERE actor_id = @actor AND request_key = @key',
          ),
          parameters: scope,
        );
        if (previous.isNotEmpty) {
          final [saved, status, body] = previous.single;
          if (saved != fingerprint) {
            return _problem(
              const ProblemDto(
                status: 422,
                code: ErrorCodes.idempotencyKeyReused,
                title: 'Key already used for a different scan',
              ),
            );
          }
          return (status: status! as int, body: body! as String, replayed: true);
        }
        final reply = await _apply(tx, scan, actor, clock);
        await tx.execute(
          Sql.named('''
          INSERT INTO admission_responses (actor_id, request_key, fingerprint, status, body)
          VALUES (@actor, @key, @fingerprint, @status, @body)
        '''),
          parameters: {...scope, 'fingerprint': fingerprint, 'status': reply.status, 'body': reply.body},
        );
        return reply;
      });

  Future<AdmissionReply> _apply(Session tx, AdmissionScan scan, User actor, Clock clock) async {
    final store = TicketingStore(tx);
    final ticket = await store.ticket(scan.ticketId, lock: true);
    if (ticket == null || ticket.eventId != scan.eventId) return _problem(const NotFound().toProblem());
    final event = await store.event(scan.eventId);
    if (event == null || !AccessPolicy.canListEvent(actor, event)) return _problem(const NotFound().toProblem());
    final identity = {'ticket': ticket.id.value, 'actor': actor.id.value, 'scan': scan.scanId};
    if (ticket.status is Used) {
      final recorded = await tx.execute(
        Sql.named('''
        SELECT 1 FROM admission_scans WHERE ticket_id = @ticket AND actor_id = @actor AND scan_id = @scan
      '''),
        parameters: identity,
      );
      if (recorded.isNotEmpty) return _accepted(ticket);
    }
    switch (admitTicket(ticket, by: actor, now: clock.now())) {
      case Failure(:final error):
        return _problem(error.toProblem());
      case Success(:final value):
        await store.changeStatus(value, from: ticket.status);
        await tx.execute(
          Sql.named('''
          INSERT INTO admission_scans (ticket_id, actor_id, scan_id, observed_at)
          VALUES (@ticket, @actor, @scan, @observed)
        '''),
          parameters: {...identity, 'observed': scan.scannedAt.toUtc()},
        );
        return _accepted(value);
    }
  }
}
