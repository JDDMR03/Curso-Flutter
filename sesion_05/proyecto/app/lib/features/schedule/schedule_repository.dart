import 'dart:convert';

import 'package:http/http.dart' as http;

import 'class_session.dart';

const portalUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://campus-agenda-fime.dios-morenor.chatgpt.site',
);

class ApiException implements Exception {
  final int status;
  final String message;
  const ApiException(this.status, this.message);
  @override
  String toString() => message;
}

abstract class ScheduleRepository {
  Future<Schedule> load();
  Future<void> save(ClassSession item, int revision, {bool create = false});
  Future<void> remove(String id, int revision);
  Future<void> revoke();
  void close();
}

class ApiScheduleRepository implements ScheduleRepository {
  final String token;
  final http.Client client;
  ApiScheduleRepository(this.token, {http.Client? client})
    : client = client ?? http.Client();
  Future<dynamic> _request(
    String path,
    String method, [
    Map<String, dynamic>? data,
  ]) async {
    final request = http.Request(method, Uri.parse('$portalUrl/api/v1$path'));
    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    });
    if (data != null) request.body = jsonEncode(data);
    try {
      final response = await http.Response.fromStream(
        await client.send(request).timeout(const Duration(seconds: 15)),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 204) return null;
      dynamic value;
      try {
        value = jsonDecode(response.body);
      } catch (_) {
        throw const ApiException(
          0,
          'El servicio no devolvió datos. Revisa el acceso al portal.',
        );
      }
      if (response.statusCode >= 400) {
        throw ApiException(
          response.statusCode,
          value['error']?['message'] as String? ??
              'No se pudo completar la solicitud.',
        );
      }
      return value;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        0,
        'No pudimos conectar. Revisa tu conexión e intenta de nuevo.',
      );
    }
  }

  @override
  Future<Schedule> load() async => Schedule.fromJson(
    await _request('/me/schedule', 'GET') as Map<String, dynamic>,
  );
  @override
  Future<void> save(
    ClassSession item,
    int revision, {
    bool create = false,
  }) async {
    await _request(
      '/me/classes${create ? '' : '/${item.id}'}',
      create ? 'POST' : 'PATCH',
      {...item.toJson(), 'revision': revision},
    );
  }

  @override
  Future<void> remove(String id, int revision) async {
    await _request('/me/classes/$id?revision=$revision', 'DELETE');
  }

  @override
  Future<void> revoke() async {
    await _request('/me/device', 'DELETE');
  }

  @override
  void close() => client.close();
}

class MemoryScheduleRepository implements ScheduleRepository {
  List<ClassSession> items = List.of(demoClasses);
  int revision = 0;
  @override
  Future<Schedule> load() async =>
      Schedule(classes: List.of(items), revision: revision);
  @override
  Future<void> save(ClassSession item, int rev, {bool create = false}) async {
    if (create) {
      items.add(item);
    } else {
      items = items.map((c) => c.id == item.id ? item : c).toList();
    }
    revision++;
  }

  @override
  Future<void> remove(String id, int rev) async {
    items.removeWhere((c) => c.id == id);
    revision++;
  }

  @override
  Future<void> revoke() async {}
  @override
  void close() {}
}
