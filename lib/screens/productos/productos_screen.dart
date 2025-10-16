import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frutos_secos/models/producto.dart';
import 'package:frutos_secos/providers/producto_provider.dart';
import 'package:frutos_secos/providers/categoria_provider.dart';

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  String categoriaSeleccionada = 'Todas';
  String busqueda = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prod = context.read<ProductosProvider>();
      final cat = context.read<CategoriaProvider>();
      prod.cargarProductos();
      cat.cargar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prodProvider = context.watch<ProductosProvider>();
    final catProvider = context.watch<CategoriaProvider>();
    final cs = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
      fontSize: 16,
    );
    final subtitleStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontSize: 13,
      color: cs.onSurface.withValues(alpha: 0.7),
    );

    List<Producto> productos = prodProvider.productos;
    if (busqueda.isNotEmpty) {
      productos = prodProvider.buscarProducto(busqueda);
    } else if (categoriaSeleccionada != 'Todas') {
      productos = prodProvider.filtrarPorCategoria(categoriaSeleccionada);
    }

    Widget content;
    if (prodProvider.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (prodProvider.errorMessage != null) {
      content = Center(child: Text(prodProvider.errorMessage!));
    } else if (productos.isEmpty) {
      content = const Center(child: Text('No hay productos'));
    } else {
      content = ListView.builder(
        itemCount: productos.length,
        itemBuilder: (_, i) {
          final p = productos[i];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              minLeadingWidth: 56,
              leading: SizedBox(
                width: 56,
                height: 56,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    p.imagenUrl.isEmpty
                        ? 'https://cdn-icons-png.flaticon.com/512/7060/7060131.png'
                        : p.imagenUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.local_grocery_store),
                  ),
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      p.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _PricePill(value: p.precio),
                ],
              ),
              subtitle: Text(
                '${p.categoria} • ${p.estado}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: subtitleStyle,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _IconCompact(
                    tooltip: 'Agregar al carrito',
                    icon: Icons.add_shopping_cart,
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Producto agregado al carrito'),
                      ),
                    ),
                  ),
                  _IconCompact(
                    tooltip: 'Ver',
                    icon: Icons.visibility_outlined,
                    onTap: () => _showDetalleProducto(p),
                  ),
                  _IconCompact(
                    tooltip: 'Editar',
                    icon: Icons.edit,
                    onTap: () => _showUpsertDialog(context, producto: p),
                  ),
                  _IconCompact(
                    tooltip: 'Eliminar',
                    icon: Icons.delete_outline,
                    onTap: () async {
                      final ok = await prodProvider.eliminarProducto(p.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok ? 'Producto eliminado' : 'Error al eliminar',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final navigator = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);
              try {
                await FirebaseAuth.instance.signOut();
                if (!mounted) return;
                navigator.pushReplacementNamed('/login');
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text('Error al cerrar sesión: $e')),
                );
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showUpsertDialog(context),
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Buscar producto...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => setState(() => busqueda = v),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: categoriaSeleccionada,
                  items: catProvider.categorias
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => categoriaSeleccionada = v ?? 'Todas'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Future<void> _showUpsertDialog(
    BuildContext context, {
    Producto? producto,
  }) async {
    final nombreCtrl = TextEditingController(text: producto?.nombre ?? '');
    final precioCtrl = TextEditingController(
      text: producto?.precio.toString() ?? '',
    );
    final imagenCtrl = TextEditingController(text: producto?.imagenUrl ?? '');
    final categoriaCtrl = TextEditingController(
      text: producto?.categoria ?? 'General',
    );
    final isEdit = producto != null;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEdit ? 'Editar producto' : 'Nuevo producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Nombre'),
                controller: nombreCtrl,
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'Precio'),
                controller: precioCtrl,
                keyboardType: TextInputType.number,
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'URL imagen'),
                controller: imagenCtrl,
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Categoría (solo UI)',
                ),
                controller: categoriaCtrl,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final p = Producto(
                id: producto?.id ?? 0,
                nombre: nombreCtrl.text.trim(),
                precio: double.tryParse(precioCtrl.text.trim()) ?? 0,
                imagenUrl: imagenCtrl.text.trim(),
                categoria: categoriaCtrl.text.trim().isEmpty
                    ? 'General'
                    : categoriaCtrl.text.trim(),
              );
              final prov = context.read<ProductosProvider>();
              final navigator = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);

              final ok = isEdit
                  ? await prov.editarProducto(p)
                  : await prov.agregarProducto(p);
              if (!mounted) return;
              navigator.pop();
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? (isEdit
                              ? 'Producto actualizado'
                              : 'Producto agregado')
                        : 'Error en la operación',
                  ),
                ),
              );
            },
            child: Text(isEdit ? 'Guardar' : 'Crear'),
          ),
        ],
      ),
    );
  }

  void _showDetalleProducto(Producto p) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(p.nombre, maxLines: 2, overflow: TextOverflow.ellipsis),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  p.imagenUrl.isEmpty
                      ? 'https://cdn-icons-png.flaticon.com/512/7060/7060131.png'
                      : p.imagenUrl,
                  width: 180,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.local_grocery_store, size: 48),
                ),
              ),
              const SizedBox(height: 12),
              Text('Categoría: ${p.categoria}'),
              Text('Estado: ${p.estado}'),
              Text('Precio: \$${p.precio.toStringAsFixed(0)}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _PricePill extends StatelessWidget {
  final double value;
  const _PricePill({required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TextButton(
      onPressed: () {},
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
      ),
      child: Text(
        '\$${value.toStringAsFixed(0)}',
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}

class _IconCompact extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  const _IconCompact({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
      onPressed: onTap,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      visualDensity: const VisualDensity(horizontal: -3, vertical: -3),
    );
  }
}
