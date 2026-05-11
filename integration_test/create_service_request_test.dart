import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'test_helper.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Create Service Request Flow (CST-01)', () {
    testWidgets('Should successfully traverse wizard to create a service request', (tester) async {
      await TestHelper.login(tester);

      // 1. Navegar a la pestaña de Servicios en el Bottom Nav Bar
      // El índice 2 es "Servicios" (tiene el icono Icons.handyman en _buildNavItem)
      await TestHelper.navigateToBottomTab(tester, 2);

      // Esperar a que cargue la lista de solicitudes
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // 2. Tocar el botón "Nueva" usando la Key inyectada
      final createRequestBtn = find.byKey(const Key('create_request_button'));
      expect(createRequestBtn, findsOneWidget);
      await tester.tap(createRequestBtn);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // 3. Paso 1: Seleccionar Vehículo
      // La vista lista las tarjetas (Cards) de los vehículos registrados. Seleccionamos el primero.
      final vehicleCard = find.byType(Card).first;
      expect(vehicleCard, findsWidgets, reason: 'Debería haber al menos un vehículo registrado');
      await tester.tap(vehicleCard);
      await tester.pumpAndSettle();

      // Pulsamos Siguiente (usando nuestra Key)
      final nextBtnStep1 = find.byKey(const Key('next_step_button'));
      expect(nextBtnStep1, findsOneWidget);
      await tester.tap(nextBtnStep1);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // 4. Paso 2: Seleccionar Servicios
      // Elegimos "Solicitud Personalizada" a través de su Key
      final customOption = find.byKey(const Key('request_custom_option'));
      expect(customOption, findsOneWidget);
      await tester.tap(customOption);
      await tester.pumpAndSettle();

      // Pulsamos Siguiente (usando nuestra Key)
      final nextBtnStep2 = find.byKey(const Key('next_step_button'));
      expect(nextBtnStep2, findsOneWidget);
      await tester.tap(nextBtnStep2);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // 5. Paso 3: Ubicación y Detalles
      // Obtener ubicación
      final locationBtn = find.byKey(const Key('get_location_button'));
      expect(locationBtn, findsOneWidget);
      await tester.tap(locationBtn);
      
      // Esperar tiempo adicional para que el servicio GPS recupere la ubicación real o simulada (puede tardar en el simulador)
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Ingresar descripción de la solicitud
      final descriptionField = find.byKey(const Key('request_description_field'));
      expect(descriptionField, findsOneWidget);
      await tester.enterText(
        descriptionField, 
        'Test de integración: Mi vehículo hace un ruido extraño al frenar y el pedal vibra ligeramente.'
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      // Enviar solicitud
      final submitBtn = find.byKey(const Key('submit_request_button'));
      expect(submitBtn, findsOneWidget);
      await tester.tap(submitBtn);

      // Esperar respuesta del backend HTTP -> Spring Boot
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // 6. Validación
      // Verificamos que hemos regresado a la pantalla anterior validando la presencia del botón "Nueva" nuevamente
      expect(find.byKey(const Key('create_request_button')), findsOneWidget);
      
      // Asegurarse de que no haya diálogos de error en la pantalla
      expect(find.text('Error'), findsNothing);
    });
  });
}
