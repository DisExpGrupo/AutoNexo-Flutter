import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'test_helper.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Vehicle Management Flow (CST-04)', () {
    testWidgets('Should be able to add a new vehicle through the real UI and persist it', (tester) async {
      // 1. Iniciar sesión en la app
      await TestHelper.login(tester);

      // 2. Navegar a la pestaña "Vehículos" en el CustomBottomNavBar (índice 1)
      await TestHelper.navigateToBottomTab(tester, 1);

      // Esperar a que el VehiclesCubit cargue la lista desde el backend
      await tester.pumpAndSettle(const Duration(seconds: 4));

      // 3. Buscar el botón para agregar vehículo
      // Intentar buscar el FAB primero
      final fabFinder = find.byKey(const Key('add_vehicle_fab'));
      // Intentar buscar el contenedor del empty state si el FAB no está visible o si la lista está vacía
      final emptyStateFinder = find.byKey(const Key('add_vehicle_empty_state'));
      
      if (fabFinder.evaluate().isNotEmpty) {
        // La lista tiene vehículos y el FAB está visible
        await tester.tap(fabFinder);
      } else if (emptyStateFinder.evaluate().isNotEmpty) {
        // La lista está vacía, buscamos el botón dentro del empty state por texto
        final emptyBtn = find.descendant(
          of: emptyStateFinder, 
          matching: find.text('Registrar Vehículo')
        );
        expect(emptyBtn, findsOneWidget, reason: 'El botón de "Registrar Vehículo" debe existir en el EmptyState');
        await tester.tap(emptyBtn);
      } else {
        fail('No se pudo encontrar el botón para agregar vehículo en la pantalla');
      }

      // Esperar la transición a AddVehiclePage
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // 4. Llenar el formulario de registro de vehículo
      
      // Seleccionar Marca
      final brandDropdown = find.byKey(const Key('vehicle_brand_dropdown'));
      expect(brandDropdown, findsOneWidget);
      await tester.tap(brandDropdown);
      await tester.pumpAndSettle();
      
      // El Dropdown abre un menú flotante; seleccionamos la primera opción disponible
      final brandPopup = find.byType(Scrollable).last;
      final brandOption = find.descendant(of: brandPopup, matching: find.byType(Text)).first;
      await tester.tap(brandOption);
      await tester.pumpAndSettle();

      // Ingresar Modelo
      final modelField = find.byKey(const Key('vehicle_model_field'));
      expect(modelField, findsOneWidget);
      await tester.enterText(modelField, 'Corolla E2E Test');
      await tester.pumpAndSettle();

      // Seleccionar Año
      final yearDropdown = find.byKey(const Key('vehicle_year_dropdown'));
      expect(yearDropdown, findsOneWidget);
      await tester.tap(yearDropdown);
      await tester.pumpAndSettle();
      
      // Seleccionar un año de la lista (ejemplo: '2020')
      final yearOption = find.text('2020').last;
      await tester.tap(yearOption);
      await tester.pumpAndSettle();

      // Ingresar Placa (dinámica para evitar duplicados en Base de Datos Real)
      // Usamos los últimos 5 dígitos del timestamp para crear una placa pseudo-aleatoria
      final plateField = find.byKey(const Key('vehicle_plate_field'));
      expect(plateField, findsOneWidget);
      final uniqueSuffix = DateTime.now().millisecondsSinceEpoch.toString().substring(8);
      final testPlate = 'TST-$uniqueSuffix';
      await tester.enterText(plateField, testPlate);
      
      // Quitar foco para cerrar el teclado y evitar que bloquee botones
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      // 5. Enviar el formulario
      final submitBtn = find.byKey(const Key('submit_vehicle_button'));
      expect(submitBtn, findsOneWidget);
      await tester.tap(submitBtn);

      // Esperar la respuesta HTTP del backend (Spring Boot -> MySQL)
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // 6. Validación Final
      // Verificar que no haya validaciones de formulario fallidas
      expect(find.text('La placa es requerida'), findsNothing);
      expect(find.text('El modelo es requerido'), findsNothing);
      
      // Esperar a que el Navigator.pop suceda y se recargue la lista de vehículos en VehiclesListPage
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Verificar que la nueva placa creada aparece en la interfaz persistida
      // Utilizamos textContaining por si el widget VehicleCard concatena o manipula la visualización de la placa
      expect(
        find.textContaining(testPlate), 
        findsWidgets, 
        reason: 'La placa generada dinámicamente $testPlate debe aparecer persistida en la lista'
      );
    });
  });
}
