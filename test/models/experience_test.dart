import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/experience.dart';

void main() {
  group('Experience JSON', () {
    test('fromJson then toJson round-trips writable fields', () {
      final json = <String, dynamic>{
        'id': 'exp-1',
        'title': 'Data Scientist Intern',
        'description': 'Analisis data.',
        'organization': 'Google',
        'start_date': '2024-06-01T00:00:00.000Z',
        'end_date': '2024-08-31T00:00:00.000Z',
        'image_url': 'https://example.com/img.png',
        'love_count': 3,
        'is_loved': false,
        'loved_by_names': 'alice',
      };

      final experience = Experience.fromJson(json);
      final output = experience.toJson();

      expect(experience.id, 'exp-1');
      expect(experience.isOngoing, isFalse);
      expect(output, {
        'title': 'Data Scientist Intern',
        'organization': 'Google',
        'description': 'Analisis data.',
        'start_date': '2024-06-01T00:00:00.000Z',
        'end_date': '2024-08-31T00:00:00.000Z',
        'image_url': 'https://example.com/img.png',
      });
      expect(
        Experience.fromJson({...output, 'id': 'exp-1'}).title,
        'Data Scientist Intern',
      );
    });

    test('applies defaults for missing optional fields', () {
      final experience = Experience.fromJson({
        'title': 'Volunteer',
        'description': 'Mengajar.',
      });

      expect(experience.id, isNull);
      expect(experience.organization, '');
      expect(experience.startDate, isNull);
      expect(experience.isOngoing, isTrue);
      expect(experience.imageUrl, '');
      expect(experience.loveCount, 0);
      expect(experience.isLoved, isFalse);
      expect(experience.lovedByNames, '');
    });
  });
}
