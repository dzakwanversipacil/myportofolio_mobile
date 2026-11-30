import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

Finder formField(String name) => find.byKey(ValueKey('experience-$name'));
Finder educationField(String name) => find.byKey(ValueKey('education-$name'));

const testToken = 'test-token';

Future<void> openExperienceFromHome(
  WidgetTester tester, {
  http.Client? client,
  String? token = testToken,
}) async {
  await tester.pumpWidget(
    MyApp(
      apiClient: ApiClient(client: client, baseUrl: 'http://test'),
      initialToken: token,
    ),
  );
  await tester.pumpAndSettle();
  final experienceAction = find.text('Tambah Pengalaman');
  await tester.ensureVisible(experienceAction);
  await tester.tap(experienceAction);
  await tester.pumpAndSettle();
}

Future<void> fillValidExperience(WidgetTester tester) async {
  await tester.enterText(formField('title'), 'Flutter Developer');
  await tester.enterText(formField('organization'), 'Open Source Community');
  await tester.enterText(formField('description'), 'Deskripsi.');
  await tester.ensureVisible(formField('start-date'));
  await tester.tap(formField('start-date'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();

  final saveButton = formField('save');
  await tester.ensureVisible(saveButton);
  await tester.tap(saveButton);
  await tester.pumpAndSettle();
}

Future<void> openEducationFromHome(WidgetTester tester) async {
  await tester.pumpWidget(MyApp(apiClient: ApiClient()));
  await tester.pumpAndSettle();
  final educationAction = find.text('Tambah Pendidikan');
  await tester.ensureVisible(educationAction);
  await tester.tap(educationAction);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('experience form is reachable from the home action card', (
    tester,
  ) async {
    await openExperienceFromHome(tester);

    expect(find.text('Pengalaman Baru'), findsOneWidget);
    expect(formField('title'), findsOneWidget);
    expect(formField('start-date'), findsOneWidget);
  });

  testWidgets('drawer opens experience form and Home returns to main page', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(apiClient: ApiClient(), initialToken: testToken),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Experience'));
    await tester.pumpAndSettle();

    expect(find.text('Pengalaman Baru'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang di MyPortfolio Mobile!'), findsOneWidget);
  });

  testWidgets('experience form validates required inputs', (tester) async {
    await openExperienceFromHome(tester);

    final saveButton = formField('save');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Judul pengalaman tidak boleh kosong.'), findsOneWidget);
    expect(find.text('Organisasi tidak boleh kosong.'), findsOneWidget);
    expect(find.text('Deskripsi tidak boleh kosong.'), findsOneWidget);
    expect(find.text('Tanggal mulai harus dipilih.'), findsOneWidget);
    expect(find.text('Ringkasan Pengalaman'), findsNothing);
  });

  testWidgets('opening experience form while logged out shows login', (
    tester,
  ) async {
    await openExperienceFromHome(tester, token: null);

    expect(find.text('Pengalaman Baru'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
  });

  testWidgets('401 on save clears the session and asks to log in again', (
    tester,
  ) async {
    final client = MockClient(
      (request) async => http.Response('{"detail": "Invalid token."}', 401),
    );

    await openExperienceFromHome(tester, client: client);
    await fillValidExperience(tester);

    expect(find.text('Sesi berakhir. Silakan login ulang.'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
  });

  testWidgets('non-401 error on save shows a SnackBar', (tester) async {
    final client = MockClient(
      (request) async => http.Response('{"title": ["bad"]}', 400),
    );

    await openExperienceFromHome(tester, client: client);
    await fillValidExperience(tester);

    expect(find.text('Gagal menyimpan pengalaman (400).'), findsOneWidget);
    expect(find.text('Pengalaman Baru'), findsOneWidget);
  });

  testWidgets('experience list shows error with retry, then empty state', (
    tester,
  ) async {
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      if (calls == 1) return http.Response('boom', 500);
      return http.Response('[]', 200);
    });

    await tester.pumpWidget(
      MyApp(
        apiClient: ApiClient(client: client, baseUrl: 'http://test'),
      ),
    );
    await tester.pumpAndSettle();
    final listAction = find.text('Lihat Pengalaman');
    await tester.ensureVisible(listAction);
    await tester.tap(listAction);
    await tester.pumpAndSettle();

    expect(find.textContaining('Failed to load experiences'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('No experiences found.'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('valid experience is posted with token and shown in the list', (
    tester,
  ) async {
    http.Request? postRequest;
    final saved = <Map<String, dynamic>>[];
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v1/experience/');
      if (request.method == 'POST') {
        postRequest = request;
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final created = {
          ...body,
          'id': 'exp-1',
          'love_count': 0,
          'is_loved': false,
          'loved_by_names': '',
        };
        saved.add(created);
        return http.Response(jsonEncode(created), 201);
      }
      return http.Response(jsonEncode(saved), 200);
    });

    await openExperienceFromHome(tester, client: client);

    await tester.enterText(formField('title'), 'Flutter Developer');
    await tester.enterText(formField('organization'), 'Open Source Community');
    await tester.enterText(
      formField('description'),
      'Membangun aplikasi portofolio lintas platform.',
    );
    await tester.enterText(
      formField('image-url'),
      'https://example.com/experience.png',
    );

    await tester.ensureVisible(formField('start-date'));
    await tester.tap(formField('start-date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final saveButton = formField('save');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(postRequest, isNotNull);
    expect(postRequest!.headers['Authorization'], 'Token $testToken');
    final sentBody = jsonDecode(postRequest!.body) as Map<String, dynamic>;
    expect(sentBody['title'], 'Flutter Developer');
    expect(sentBody['organization'], 'Open Source Community');
    expect(sentBody['image_url'], 'https://example.com/experience.png');
    expect(sentBody['start_date'], isNotNull);
    expect(sentBody['end_date'], isNull);
    expect(sentBody.containsKey('id'), isFalse);

    expect(find.text('Pengalaman berhasil disimpan!'), findsOneWidget);
    expect(find.text('Masih berlangsung'), findsOneWidget);

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Experiences'), findsOneWidget);
    expect(find.text('Flutter Developer'), findsOneWidget);
    expect(find.text('Open Source Community'), findsOneWidget);

    await tester.tap(find.text('Flutter Developer'));
    await tester.pumpAndSettle();

    expect(find.text('Jumlah love'), findsOneWidget);
    expect(find.text('Masih berlangsung'), findsOneWidget);
    expect(find.text('https://example.com/experience.png'), findsOneWidget);
  });

  testWidgets('education form is reachable from the home action card', (
    tester,
  ) async {
    await openEducationFromHome(tester);

    expect(find.text('Pendidikan Baru'), findsOneWidget);
    expect(educationField('organization'), findsOneWidget);
    expect(educationField('field-of-study'), findsOneWidget);
    expect(educationField('start-date'), findsOneWidget);
  });

  testWidgets('drawer opens education form and Home returns to main page', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(apiClient: ApiClient()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Education'));
    await tester.pumpAndSettle();

    expect(find.text('Pendidikan Baru'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang di MyPortfolio Mobile!'), findsOneWidget);
  });

  testWidgets('education form validates required inputs', (tester) async {
    await openEducationFromHome(tester);

    final saveButton = educationField('save');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Institusi pendidikan tidak boleh kosong.'),
      findsOneWidget,
    );
    expect(find.text('Bidang studi tidak boleh kosong.'), findsOneWidget);
    expect(find.text('Deskripsi tidak boleh kosong.'), findsOneWidget);
    expect(find.text('Tanggal mulai harus dipilih.'), findsOneWidget);
    expect(find.text('Ringkasan Pendidikan'), findsNothing);
  });

  testWidgets('valid education input appears in summary dialog', (
    tester,
  ) async {
    await openEducationFromHome(tester);

    await tester.enterText(
      educationField('organization'),
      'Universitas Indonesia',
    );
    await tester.enterText(
      educationField('field-of-study'),
      'Sistem Informasi',
    );
    await tester.enterText(
      educationField('description'),
      'Mempelajari pengembangan perangkat lunak dan proses bisnis.',
    );
    await tester.enterText(
      educationField('image-url'),
      'https://example.com/campus.png',
    );

    await tester.ensureVisible(educationField('start-date'));
    await tester.tap(educationField('start-date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final saveButton = educationField('save');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan Pendidikan'), findsOneWidget);
    expect(find.text('Institusi'), findsOneWidget);
    expect(find.text('Bidang studi'), findsOneWidget);
    expect(find.text('Universitas Indonesia'), findsNWidgets(2));
    expect(find.text('Sistem Informasi'), findsNWidgets(2));
    expect(find.text('Masih berlangsung'), findsOneWidget);
    expect(find.text('https://example.com/campus.png'), findsNWidgets(2));

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan Pendidikan'), findsNothing);
  });
}
