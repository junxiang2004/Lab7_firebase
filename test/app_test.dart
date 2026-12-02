import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_app/main.dart';

class RejectedLoginAuth extends MockFirebaseAuth {
  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async => throw FirebaseAuthException(code: 'invalid-credential');
}

void main() {
  testWidgets('Missing configuration shows setup instructions', (tester) async {
    await tester.pumpWidget(const SetupApp());
    expect(find.text('Firebase setup required'), findsOneWidget);
  });

  testWidgets(
    'Signup validates fields and returns to login after registration',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final auth = MockFirebaseAuth();
      await tester.pumpWidget(
        ServiceHubApp(auth: auth, firestore: FakeFirebaseFirestore()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('New User Account'));
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(FilledButton, 'Create Account');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Confirm your password'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('email')), 'not-an-email');
      await tester.enterText(find.byKey(const Key('password')), '123');
      await tester.enterText(
        find.byKey(const Key('confirmPassword')),
        'different',
      );
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(find.text('Use at least 6 characters'), findsOneWidget);
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(auth.currentUser, isNull);

      await tester.enterText(
        find.byKey(const Key('email')),
        'student@example.com',
      );
      await tester.enterText(find.byKey(const Key('password')), 'password123');
      await tester.enterText(
        find.byKey(const Key('confirmPassword')),
        'password123',
      );
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Account created. Please log in.'), findsOneWidget);
      expect(auth.currentUser, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Login opens services and logout clears access to protected pages',
    (tester) async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'student', email: 'student@example.com'),
      );
      final db = FakeFirebaseFirestore();
      await tester.pumpWidget(ServiceHubApp(auth: auth, firestore: db));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Login'));
      await tester.tap(find.widgetWithText(OutlinedButton, 'Login'));
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(FilledButton, 'Login');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Email is required'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('email')),
        'student@example.com',
      );
      await tester.enterText(find.byKey(const Key('password')), 'password123');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('My services'), findsOneWidget);
      expect(find.text('Logged in: student@example.com'), findsOneWidget);

      await tester.tap(find.byTooltip('Logout'));
      await tester.pumpAndSettle();
      expect(find.text('New User Account'), findsOneWidget);
      expect(find.text('My services'), findsNothing);
      final context = tester.element(find.text('New User Account'));
      expect(Navigator.canPop(context), isFalse);
      expect(auth.currentUser, isNull);
    },
  );

  testWidgets('Failed login displays a useful message and stays signed out', (
    tester,
  ) async {
    final auth = RejectedLoginAuth();
    await tester.pumpWidget(
      ServiceHubApp(auth: auth, firestore: FakeFirebaseFirestore()),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Login'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Login'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('email')),
      'student@example.com',
    );
    await tester.enterText(find.byKey(const Key('password')), 'password123');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('The email or password is incorrect.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets(
    'Create, read, update and confirmed delete persist service fields',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'student'),
      );
      final db = FakeFirebaseFirestore();
      final services = db
          .collection('users')
          .doc('student')
          .collection('services');
      await tester.pumpWidget(ServiceHubApp(auth: auth, firestore: db));
      await tester.pumpAndSettle();
      expect(find.text('No services yet'), findsOneWidget);

      await tester.tap(find.text('Add Service'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Title is required'), findsOneWidget);
      expect(find.text('Description is required'), findsOneWidget);
      expect((await services.get()).docs, isEmpty);

      await tester.enterText(
        find.byKey(const Key('serviceTitle')),
        'Room Cleaning',
      );
      await tester.enterText(
        find.byKey(const Key('serviceDescription')),
        'Weekly cleaning service',
      );
      await tester.tap(find.byKey(const Key('serviceIcon')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('repair').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Room Cleaning'), findsOneWidget);
      expect(find.text('Weekly cleaning service'), findsOneWidget);
      final document = (await services.get()).docs.single;
      expect(document.data()['icon'], 'repair');

      await tester.tap(find.widgetWithText(TextButton, 'Edit'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('serviceTitle')))
            .controller!
            .text,
        'Room Cleaning',
      );
      await tester.enterText(find.byKey(const Key('serviceTitle')), 'Laundry');
      await tester.enterText(
        find.byKey(const Key('serviceDescription')),
        'Same-day laundry',
      );
      await tester.tap(find.byKey(const Key('serviceIcon')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('delivery').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Laundry'), findsOneWidget);
      expect(find.text('Room Cleaning'), findsNothing);
      expect((await services.doc(document.id).get()).data(), {
        'title': 'Laundry',
        'description': 'Same-day laundry',
        'icon': 'delivery',
      });

      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect((await services.get()).docs, hasLength(1));
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect((await services.get()).docs, isEmpty);
      expect(find.text('No services yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Switching accounts shows only the signed-in users services', (
    tester,
  ) async {
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'alice', email: 'alice@example.com'),
    );
    final db = FakeFirebaseFirestore();
    await db.doc('users/bob/services/private').set({
      'title': 'Bob service',
      'description': 'Bob only',
      'icon': 'support',
    });
    await tester.pumpWidget(ServiceHubApp(auth: auth, firestore: db));
    await tester.pumpAndSettle();
    expect(find.text('Bob service'), findsNothing);
    expect(find.text('No services yet'), findsOneWidget);
    await auth.signOut();
    await tester.pumpAndSettle();
    auth.mockUser = MockUser(uid: 'bob', email: 'bob@example.com');
    await auth.signInWithEmailAndPassword(
      email: 'bob@example.com',
      password: 'password123',
    );
    await tester.pumpAndSettle();
    expect(find.text('Bob service'), findsOneWidget);
    expect(find.text('Logged in: bob@example.com'), findsOneWidget);
  });
}
