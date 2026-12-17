import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  Widget build(BookingStatus status) {
    return MaterialApp(
      theme: buildTheme(customerCopy),
      home: Center(child: StatusStamp(status)),
    );
  }

  double scaleOf(WidgetTester tester) {
    return tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byType(StatusStamp),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;
  }

  testWidgets('stamps the card only when the status changes', (tester) async {
    await tester.pumpWidget(build(BookingStatus.requested));
    expect(scaleOf(tester), 1);

    await tester.pumpWidget(build(BookingStatus.accepted));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('ACCEPTED'), findsOneWidget);
    expect(scaleOf(tester), greaterThan(1));

    await tester.pumpAndSettle();
    expect(scaleOf(tester), 1);
  });
}
