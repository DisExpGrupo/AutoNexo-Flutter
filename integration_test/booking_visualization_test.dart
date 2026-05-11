import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'test_helper.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Booking Visualization Flow (CST-05)', () {
    testWidgets('Should be able to view bookings via the Drawer and navigate to details', (tester) async {
      // 1. Iniciar sesión en la app (Validación contra Backend Real)
      await TestHelper.login(tester);

      // 2. Abrir el menú lateral (CustomDrawer)
      // Buscamos el ícono del menú de hamburguesa en la AppBar del HomeContent
      final menuButton = find.byIcon(Icons.menu);
      expect(menuButton, findsOneWidget, reason: 'Debe haber un botón para abrir el Drawer en la AppBar');
      await tester.tap(menuButton);
      
      // Esperar a que termine la animación del Drawer
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // 3. Navegar a la sección de "Mis Reservas"
      final bookingsMenuItem = find.text('Mis Reservas');
      expect(bookingsMenuItem, findsOneWidget, reason: 'El item "Mis Reservas" debe estar en el CustomDrawer');
      await tester.tap(bookingsMenuItem);
      
      // Esperar a que se cierre el Drawer y se ejecute la navegación a BookingsListPage
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // 4. Esperar a que BookingsCubit obtenga la data real desde el Spring Boot API
      // Le damos 5 segundos para que la petición HTTP finalice exitosamente
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verificar que no haya mensajes de error del backend en la pantalla
      expect(
        find.textContaining('Error al cargar reservas'), 
        findsNothing, 
        reason: 'El backend debe retornar la lista exitosamente sin errores de red'
      );

      // 5. Validar estado (Vacío vs Con Reservas)
      // Usamos el Key inyectado en bookings_list_page.dart para estabilidad máxima
      final firstBookingCard = find.byKey(const Key('booking_card_0'));
      
      if (firstBookingCard.evaluate().isEmpty) {
        // Escenario A: La lista está vacía, validamos el EmptyState real
        expect(
          find.textContaining('No tienes reservas de servicio aún'), 
          findsOneWidget, 
          reason: 'El estado vacío debe mostrarse cuando no hay reservas de backend'
        );
      } else {
        // Escenario B: Flujo para lista con reservas: Visualización de detalles
        
        // 6. Tocar la primera tarjeta de reserva para abrir detalles
        await tester.tap(firstBookingCard);
        
        // Esperar transición a BookingDetailPage
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Validar que se hayan renderizado los componentes de la vista de detalle
        expect(
          find.textContaining('Reserva #'), 
          findsWidgets, 
          reason: 'El título de la reserva debe estar visible en el detalle'
        );
        expect(
          find.text('Progreso del Servicio'), 
          findsOneWidget, 
          reason: 'Debe haber un timeline o progreso renderizado por los componentes de Flutter'
        );
        expect(
          find.text('Servicios a Realizar'), 
          findsOneWidget, 
          reason: 'Debe listar los servicios a realizar traídos del backend'
        );

        // 7. Navegar de regreso a la lista de reservas
        final backButton = find.byType(BackButton);
        expect(
          backButton, 
          findsOneWidget, 
          reason: 'Debe existir un botón de retroceso en la AppBar para volver al listado'
        );
        await tester.tap(backButton);

        // Esperar transición de regreso
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // 8. Validación final de estabilidad
        expect(
          find.byKey(const Key('booking_card_0')), 
          findsOneWidget, 
          reason: 'La UI debe permanecer estable después de volver a la lista y mantener el estado de BookingsCubit'
        );
      }
    });
  });
}
