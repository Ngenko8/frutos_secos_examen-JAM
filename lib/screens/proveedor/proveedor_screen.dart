import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frutos_secos/providers/proveedor_provider.dart';
import 'package:frutos_secos/models/proveedor.dart';

class ProveedorScreen extends StatefulWidget {
  const ProveedorScreen({super.key});

  @override
  State<ProveedorScreen> createState() => _ProveedorScreenState();
}

class _ProveedorScreenState extends State<ProveedorScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProveedorProvider>().cargar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProveedorProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Proveedores'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showUpsert(context),
        child: const Icon(Icons.add),
      ),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: prov.proveedores.length,
              itemBuilder: (_, i) {
                final p = prov.proveedores[i];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.local_shipping_outlined),
                    title: Text(
                      '${p.nombre} ${p.apellido}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('${p.mail} — ${p.estado}'),
                    trailing: Wrap(
                      spacing: 6,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showUpsert(context, proveedor: p),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final ok = await prov.eliminar(p.id);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'Proveedor eliminado'
                                        : 'Error al eliminar',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _showUpsert(BuildContext context, {Proveedor? proveedor}) async {
    final nombreCtrl = TextEditingController(text: proveedor?.nombre ?? '');
    final apellidoCtrl = TextEditingController(text: proveedor?.apellido ?? '');
    final mailCtrl = TextEditingController(text: proveedor?.mail ?? '');
    String estado = proveedor?.estado ?? 'Activo';
    final isEdit = proveedor != null;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEdit ? 'Editar proveedor' : 'Nuevo proveedor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Nombre'),
                controller: nombreCtrl,
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'Apellido'),
                controller: apellidoCtrl,
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'Correo'),
                controller: mailCtrl,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: estado,
                decoration: const InputDecoration(labelText: 'Estado'),
                items: const [
                  DropdownMenuItem(value: 'Activo', child: Text('Activo')),
                  DropdownMenuItem(value: 'Inactivo', child: Text('Inactivo')),
                ],
                onChanged: (v) => estado = v ?? 'Activo',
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
            child: Text(isEdit ? 'Guardar' : 'Crear'),
            onPressed: () async {
              final p = Proveedor(
                id: proveedor?.id ?? 0,
                nombre: nombreCtrl.text.trim(),
                apellido: apellidoCtrl.text.trim(),
                mail: mailCtrl.text.trim(),
                estado: estado,
              );
              final prov = context.read<ProveedorProvider>();
              final ok = isEdit ? await prov.editar(p) : await prov.agregar(p);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(ok ? 'OK' : 'Error')));
              }
            },
          ),
        ],
      ),
    );
  }
}
