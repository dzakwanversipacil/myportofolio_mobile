import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

const _baseUrl = 'http://api.test';

Map<String, dynamic> _experienceJson({String id = 'exp-1'}) => {
  'id': id,
  'title': 'Flutter Developer',
  'description': 'Membangun aplikasi mobile.',
  'organization': 'Open Source Community',
  'start_date': '2025-01-01T00:00:00Z',
  'end_date': null,
  'image_url': null,
  'love_count': 2,
  'is_loved': true,
  'loved_by_names': 'alice, bob',
};

void main() {
  group('ApiClient.getExperiences', () {
    test('sends public GET and parses the list', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(jsonEncode([_experienceJson()]), 200);
      });

      final experiences = await ApiClient(
        client: client,
        baseUrl: _baseUrl,
      ).getExperiences();

      expect(captured.method, 'GET');
      expect(captured.url.toString(), '$_baseUrl/api/v1/experience/');
      expect(captured.headers.containsKey('Authorization'), isFalse);
      expect(experiences, hasLength(1));
      expect(experiences.single.title, 'Flutter Developer');
      expect(experiences.single.organization, 'Open Source Community');
      expect(experiences.single.startDate, DateTime.utc(2025));
      expect(experiences.single.isOngoing, isTrue);
      expect(experiences.single.imageUrl, '');
      expect(experiences.single.loveCount, 2);
    });

    test('throws ApiException on non-2xx', () async {
      final client = MockClient(
        (request) async => http.Response('Server error', 500),
      );

      expect(
        ApiClient(client: client, baseUrl: _baseUrl).getExperiences(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });
  });

  group('ApiClient.createExperience', () {
    final experience = Experience(
      title: 'Flutter Developer',
      organization: 'Open Source Community',
      description: 'Membangun aplikasi mobile.',
      startDate: DateTime.utc(2025),
      id: 'should-not-be-sent',
    );

    test('POSTs snake_case JSON with the token header', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(jsonEncode(_experienceJson(id: 'new-id')), 201);
      });

      final created = await ApiClient(
        client: client,
        baseUrl: _baseUrl,
      ).createExperience(experience, token: 'abc123');

      expect(captured.method, 'POST');
      expect(captured.url.toString(), '$_baseUrl/api/v1/experience/');
      expect(captured.headers['Authorization'], 'Token abc123');
      expect(captured.headers['Content-Type'], contains('application/json'));

      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['start_date'], '2025-01-01T00:00:00.000Z');
      expect(body.containsKey('startDate'), isFalse);
      expect(body.containsKey('id'), isFalse);
      expect(body.containsKey('love_count'), isFalse);
      expect(created.id, 'new-id');
    });

    test('throws ApiException with 401 when the token is rejected', () async {
      final client = MockClient(
        (request) async => http.Response('{"detail": "Invalid token."}', 401),
      );

      expect(
        ApiClient(
          client: client,
          baseUrl: _baseUrl,
        ).createExperience(experience, token: 'expired'),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });
  });
}
