import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_tracker/data/biometric_auth_service.dart';
import 'package:portfolio_tracker/presentation/screens/auth_gate_screen.dart';

class _FakeBiometricAuthService extends BiometricAuthService {
  final List<BiometricAuthResult> results;
  int _index = 0;

  _FakeBiometricAuthService(this.results);

  @override
  Future<BiometricAuthResult> authenticate() async {
    final result = results[_index < results.length ? _index : results.length - 1];
    _index++;
    return result;
  }
}

void main() {
  testWidgets('AuthGateScreen unlocks automatically when biometric auth succeeds', (tester) async {
    final fakeAuth = _FakeBiometricAuthService([
      const BiometricAuthResult(authenticated: true),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          biometricAuthServiceProvider.overrideWithValue(fakeAuth),
        ],
        child: const MaterialApp(
          home: AuthGateScreen(
            child: Scaffold(body: Text('Unlocked Content')),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Unlocked Content'), findsOneWidget);
    expect(find.text('Unlock'), findsNothing);
  });

  testWidgets('AuthGateScreen stays locked on failure and unlocks on retry', (tester) async {
    final fakeAuth = _FakeBiometricAuthService([
      const BiometricAuthResult(
        authenticated: false,
        errorMessage: 'Authentication cancelled.',
      ),
      const BiometricAuthResult(authenticated: true),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          biometricAuthServiceProvider.overrideWithValue(fakeAuth),
        ],
        child: const MaterialApp(
          home: AuthGateScreen(
            child: Scaffold(body: Text('Unlocked Content')),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Unlocked Content'), findsNothing);
    expect(find.text('Authentication cancelled.'), findsOneWidget);
    expect(find.text('Unlock'), findsOneWidget);

    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('Unlocked Content'), findsOneWidget);
  });
}
