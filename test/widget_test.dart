import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:kitchenmanagement/main.dart';
import 'package:kitchenmanagement/viewmodels/product_viewmodel.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const KitchenManagementApp());

    // Verify that the title shows up.
    expect(find.text('Kitchen Inventory'), findsOneWidget); // Checks the AppBar title
    expect(find.byType(FloatingActionButton), findsOneWidget); // Checks the FAB exists
  });
}

