import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../shared/widgets.dart';
import '../cuenta/cuenta_screen.dart';
import '../lotes/announce_screen.dart';
import '../lotes/lotes_screen.dart';
import '../precios/precios_screen.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const _titulos = ['Lotes', 'Anunciar', 'Mi cuenta', 'Precios'];

  Future<void> _cerrarSesion(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('Se borrarán los datos guardados en este teléfono y deberá ingresar otro código.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(140, 44)), onPressed: () => Navigator.pop(c, true), child: const Text('Cerrar sesión')),
        ],
      ),
    );
    if (ok == true) await ref.read(sessionProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(realtimeProvider);
    ref.listen<AsyncValue<bool>>(connectivityProvider, (prev, next) {
      if (next.valueOrNull == true && prev?.valueOrNull == false) refrescarTodo(ref);
    });
    final tab = ref.watch(tabProvider);
    final online = ref.watch(onlineProvider);
    final p = ref.watch(sessionProvider);

    return Scaffold(
      body: Column(children: [
        AgroHeader(
          title: _titulos[tab],
          subtitle: p == null ? null : 'Productor ${p.codigo}',
          online: online,
          iniciales: p == null ? null : iniciales(p.nombre),
          onLogout: () => _cerrarSesion(context, ref),
        ),
        Expanded(
          child: IndexedStack(index: tab, children: const [LotesScreen(), AnnounceScreen(), CuentaScreen(), PreciosScreen()]),
        ),
      ]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, -2))]),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.onSurfaceVariant,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          currentIndex: tab,
          onTap: (i) => ref.read(tabProvider.notifier).state = i,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), activeIcon: Icon(Icons.inventory_2), label: 'Lotes'),
            BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), activeIcon: Icon(Icons.add_circle), label: 'Anunciar'),
            BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), activeIcon: Icon(Icons.account_balance_wallet), label: 'Mi cuenta'),
            BottomNavigationBarItem(icon: Icon(Icons.sell_outlined), activeIcon: Icon(Icons.sell), label: 'Precios'),
          ],
        ),
      ),
    );
  }
}
