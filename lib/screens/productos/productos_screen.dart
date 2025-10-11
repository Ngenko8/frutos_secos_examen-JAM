import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frutos_secos/models/producto.dart';
import 'package:frutos_secos/providers/producto_provider.dart';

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
    Future.microtask(() =>
        Provider.of<ProductosProvider>(context, listen: false)
            .cargarProductos());
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductosProvider>(context);
    List<Producto> productos = provider.productos;

    if (busqueda.isNotEmpty) {
      productos = provider.buscarProducto(busqueda);
    } else if (categoriaSeleccionada != 'Todas') {
      productos = provider.filtrarPorCategoria(categoriaSeleccionada);
    }

    return Scaffold(
      appBar: AppBar(
  title: const Text('Productos'),
  backgroundColor: Colors.brown,
  actions: [
    IconButton(
      icon: const Icon(Icons.logout, color: Colors.white),
      tooltip: 'Cerrar sesión',
      onPressed: () async {
        try {
          await FirebaseAuth.instance.signOut();
          if (context.mounted) {
            Navigator.pushReplacementNamed(context, '/login');
          }
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al cerrar sesión: $e'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      },
    ),
  ],
),


      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null
              ? Center(
                  child: Text(
                    provider.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : Column(
                  children: [
                    _buildBusqueda(),
                    _buildFiltroCategorias(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: productos.length,
                        itemBuilder: (context, index) {
                          final producto = productos[index];
                          return _TarjetaProducto(producto: producto);
                        },
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.brown,
        child: const Icon(Icons.add),
        onPressed: () {
          _mostrarFormularioNuevo(context);
        },
      ),
    );
  }

  Widget _buildBusqueda() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Buscar producto...',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onChanged: (valor) => setState(() => busqueda = valor),
      ),
    );
  }

  Widget _buildFiltroCategorias() {
    final categorias = [
      'Todas',
      'Frutas saladas',
      'Frutos secos',
      'Frutas deshidratadas'
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: DropdownButtonFormField<String>(
        value: categoriaSeleccionada,
        decoration: InputDecoration(
          labelText: 'Filtrar por categoría',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        items: categorias
            .map((cat) =>
                DropdownMenuItem(value: cat, child: Text(cat)))
            .toList(),
        onChanged: (valor) => setState(() => categoriaSeleccionada = valor!),
      ),
    );
  }

  void _mostrarFormularioNuevo(BuildContext context) {
    final nombreCtrl = TextEditingController();
    final precioCtrl = TextEditingController();
    final categoriaCtrl = TextEditingController();
    final imagenCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre')),
              TextField(
                  controller: precioCtrl,
                  decoration: const InputDecoration(labelText: 'Precio'),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: categoriaCtrl,
                  decoration: const InputDecoration(labelText: 'Categoría')),
              TextField(
                  controller: imagenCtrl,
                  decoration:
                      const InputDecoration(labelText: 'URL Imagen (opcional)')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final nuevo = Producto(
                nombre: nombreCtrl.text,
                precio: double.tryParse(precioCtrl.text) ?? 0,
                categoria: categoriaCtrl.text,
                imagenUrl: imagenCtrl.text, id: '',
              );
              await Provider.of<ProductosProvider>(context, listen: false)
                  .agregarProducto(nuevo);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }
}

class _TarjetaProducto extends StatelessWidget {
  final Producto producto;

  const _TarjetaProducto({super.key, required this.producto});

  void _mostrarDetallesProducto(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.brown.shade50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          producto.nombre,
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: Colors.brown),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                producto.imagenUrl.isNotEmpty
                    ? producto.imagenUrl
                    : 'https://cdn-icons-png.flaticon.com/512/415/415733.png',
                height: 130,
                width: 130,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.image_not_supported, size: 80),
              ),
            ),
            const SizedBox(height: 10),
            Text('Precio: \$${producto.precio.toStringAsFixed(0)}'),
            Text('Categoría: ${producto.categoria}'),
            const SizedBox(height: 10),
            const Text(
              'Detalles adicionales del producto...',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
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

  void _mostrarAgregado(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Producto agregado exitosamente'),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _mostrarFormularioEdicion(BuildContext context, Producto producto) {
    final nombreCtrl = TextEditingController(text: producto.nombre);
    final precioCtrl = TextEditingController(text: producto.precio.toString());
    final categoriaCtrl = TextEditingController(text: producto.categoria);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar producto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre')),
            TextField(
                controller: precioCtrl,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number),
            TextField(
                controller: categoriaCtrl,
                decoration: const InputDecoration(labelText: 'Categoría')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final actualizado = Producto(
                id: producto.id,
                nombre: nombreCtrl.text,
                precio: double.tryParse(precioCtrl.text) ?? 0,
                categoria: categoriaCtrl.text,
                imagenUrl: producto.imagenUrl,
              );
              await Provider.of<ProductosProvider>(context, listen: false)
                  .actualizarProducto(actualizado);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            producto.imagenUrl.isNotEmpty
                ? producto.imagenUrl
                : 'https://cdn-icons-png.flaticon.com/512/415/415733.png',
            height: 50,
            width: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.apple, color: Colors.brown, size: 50),
          ),
        ),
        title: Text(producto.nombre,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.brown.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '\$${producto.precio.toStringAsFixed(0)}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.brown),
              ),
            ),
            Text('Categoría: ${producto.categoria}'),
          ],
        ),
trailing: Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    IconButton(
      icon: const Icon(Icons.info_outline, color: Colors.brown),
      onPressed: () => _mostrarDetallesProducto(context),
    ),
    IconButton(
      icon: const Icon(Icons.shopping_cart_outlined, color: Colors.green),
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${producto.nombre} agregado al carrito'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green.shade600,
          ),
        );
      },
    ),
    IconButton(
      icon: const Icon(Icons.edit, color: Colors.blueAccent),
      onPressed: () => _mostrarFormularioEdicion(context, producto),
    ),
    IconButton(
      icon: const Icon(Icons.delete, color: Colors.redAccent),
      onPressed: () {
        Provider.of<ProductosProvider>(context, listen: false)
            .eliminarProducto(producto.id!);
      },
    ),
  ],
),

      ),
    );
  }
}
