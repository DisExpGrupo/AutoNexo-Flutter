import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'test_helper.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Search Workshops Flow (CST-02)', () {
    testWidgets('Should be able to search and view workshops handling GPS degradation safely', (tester) async {
      // 1. Iniciar sesión (Validación contra Backend Real)
      await TestHelper.login(tester);

      // 2. Navegar a la sección "Talleres" usando CustomBottomNavBar (Index 3)
      await TestHelper.navigateToBottomTab(tester, 3);

      // 3. Esperar que WorkshopsCubit.initialize() ejecute su petición inicial al backend
      // Se utiliza un tiempo generoso de 5s para evitar fallos por latencia de red en BD real
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verificar que el backend respondió exitosamente (no hay error general mostrado)
      expect(
        find.textContaining('Error al buscar talleres'), 
        findsNothing, 
        reason: 'El API debe retornar 200 OK independientemente de la disponibilidad estricta de GPS en el emulador'
      );

      // 4. Interacción segura con Filtros (Abre el BottomSheet)
      // Usamos el Key inyectado para evitar presionar íconos similares
      final filterBtn = find.byKey(const Key('workshop_filter_button'));
      expect(filterBtn, findsOneWidget, reason: 'El botón de filtros debe estar disponible en la AppBar (o EmptyState)');
      await tester.tap(filterBtn);
      
      // Esperar a que el BottomSheet termine su animación de entrada
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Verificar que el slider está presente
      expect(
        find.byKey(const Key('workshop_radius_slider')), 
        findsOneWidget, 
        reason: 'El slider del radio debe renderizarse correctamente dentro del BottomSheet de filtros'
      );

      // 5. Aplicar Filtros (Cierra BottomSheet y simula interacción intencional con el backend)
      final applyBtn = find.byKey(const Key('workshop_apply_filters_button'));
      expect(applyBtn, findsOneWidget, reason: 'El botón de "Aplicar Filtros" debe estar interactuable');
      await tester.tap(applyBtn);

      // Esperar que el modal se cierre y la lista termine de refrescar (Cubit.updateSearchRadius)
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // 6. Validación Condicional del Estado (Empty vs Populated)
      // Esta estructura previene que el test falle si la base de datos real está vacía o el emulador de CI no inyecta GPS
      final firstWorkshopCard = find.byKey(const Key('workshop_card_0'));
      
      if (firstWorkshopCard.evaluate().isEmpty) {
        // Escenario A: Base de datos vacía o coordenadas restringidas
        expect(
          find.textContaining('No se encontraron talleres'), 
          findsOneWidget,
          reason: 'El EmptyState de talleres debe mostrarse correctamente al no haber resultados en el radio seleccionado'
        );
      } else {
        // Escenario B: Resultados encontrados. Proceder con flujo de visualización profunda de detalles.
        
        // 7. Navegar a los Detalles del Taller (Invoca WorkshopsCubit.loadWorkshopProfile)
        await tester.tap(firstWorkshopCard);
        
        // Esperar transición a WorkshopDetailPage y carga HTTP del perfil
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Validar que se ha renderizado exitosamente WorkshopDetailPage
        // Verificamos elementos universales esperados del detalle
        expect(
          find.byType(BackButton), 
          findsOneWidget, 
          reason: 'Debe haber un BackButton nativo en la vista para retornar a la lista'
        );
        expect(
          find.textContaining('Servicios'), 
          findsWidgets, 
          reason: 'La sección "Servicios (N)" debe renderizarse basada en la data retornada por el endpoint del perfil'
        );

        // 8. Navegación de Retorno (Backwards Stability)
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Verificar la persistencia de la interfaz original
        expect(
          find.byKey(const Key('workshop_card_0')), 
          findsOneWidget,
          reason: 'La lista de resultados debe mantenerse estable (el BLoC no debió perder estado) tras volver de detalles'
        );
      }
    });
  });
}
