import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:contacts_service/contacts_service.dart';

/// Pantalla que demuestra el uso de permisos de Contactos
/// Permite leer contactos y crear nuevos contactos
class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<Contact> _contacts = [];
  bool _hasPermission = false;
  String _statusMessage = 'Presiona el botón para solicitar permisos';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  /// Verifica si ya tenemos el permiso de contactos
  Future<void> _checkPermission() async {
    final status = await Permission.contacts.status;
    setState(() {
      _hasPermission = status.isGranted;
      if (_hasPermission) {
        _statusMessage = 'Permiso de contactos concedido';
      }
    });
  }

  /// Solicita permisos de contactos al usuario
  Future<void> _requestPermission() async {
    setState(() {
      _statusMessage = 'Solicitando permiso...';
    });

    final status = await Permission.contacts.request();

    setState(() {
      _hasPermission = status.isGranted;
      if (status.isGranted) {
        _statusMessage = '✅ Permiso concedido';
      } else if (status.isDenied) {
        _statusMessage = '❌ Permiso denegado';
      } else if (status.isPermanentlyDenied) {
        _statusMessage = '⚠️ Permiso denegado permanentemente. Ve a Configuración';
      }
    });

    if (status.isPermanentlyDenied) {
      // Abre la configuración de la aplicación
      await openAppSettings();
    }
  }

  /// Lee los contactos del dispositivo
  Future<void> _readContacts() async {
    if (!_hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Necesitas conceder permisos primero')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Leyendo contactos...';
    });

    try {
      // Obtener todos los contactos
      Iterable<Contact> contacts = await ContactsService.getContacts();

      setState(() {
        _contacts = contacts.toList();
        _isLoading = false;
        _statusMessage = 'Encontrados ${_contacts.length} contactos';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Se encontraron ${_contacts.length} contactos'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error al leer contactos: $e';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Crea un nuevo contacto de prueba
  Future<void> _createContact() async {
    if (!_hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Necesitas conceder permisos primero')),
        );
      }
      return;
    }

    setState(() {
      _statusMessage = 'Creando contacto...';
    });

    try {
      // Crear un nuevo contacto
      Contact newContact = Contact(
        givenName: 'Contacto',
        familyName: 'Prueba Flutter',
        phones: [
          Item(label: 'mobile', value: '1234567890'),
        ],
        emails: [
          Item(label: 'work', value: 'prueba@flutter.dev'),
        ],
      );

      // Guardar el contacto
      await ContactsService.addContact(newContact);

      setState(() {
        _statusMessage = '✅ Contacto creado exitosamente';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contacto creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }

      // Actualizar la lista de contactos
      await _readContacts();
    } catch (e) {
      setState(() {
        _statusMessage = 'Error al crear contacto: $e';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Busca un contacto específico por nombre
  Future<void> _searchContact(String query) async {
    if (!_hasPermission || query.isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Buscando "$query"...';
    });

    try {
      Iterable<Contact> contacts = await ContactsService.getContacts(query: query);

      setState(() {
        _contacts = contacts.toList();
        _isLoading = false;
        _statusMessage = 'Encontrados ${_contacts.length} resultados para "$query"';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error en la búsqueda: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permisos de Contactos'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Card con información del estado
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(
                          _hasPermission ? Icons.check_circle : Icons.warning,
                          color: _hasPermission ? Colors.green : Colors.orange,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _statusMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Botón para solicitar permisos
                ElevatedButton.icon(
                  onPressed: _requestPermission,
                  icon: const Icon(Icons.security),
                  label: const Text('Solicitar Permisos'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(12),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),

                // Botones de acción
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _hasPermission && !_isLoading ? _readContacts : null,
                        icon: const Icon(Icons.contacts, size: 20),
                        label: const Text('Leer'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _hasPermission && !_isLoading ? _createContact : null,
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text('Crear'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Campo de búsqueda
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Buscar contacto',
                    hintText: 'Ingresa un nombre...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabled: _hasPermission && !_isLoading,
                  ),
                  onSubmitted: _searchContact,
                ),
              ],
            ),
          ),

          // Divider
          const Divider(height: 1),

          // Lista de contactos
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Cargando contactos...'),
                      ],
                    ),
                  )
                : _contacts.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.contacts_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No hay contactos para mostrar',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Presiona "Leer" para cargar los contactos',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _contacts.length,
                        itemBuilder: (context, index) {
                          final contact = _contacts[index];
                          final displayName = contact.displayName ?? 'Sin nombre';
                          final phone = contact.phones?.isNotEmpty == true
                              ? contact.phones!.first.value
                              : 'Sin teléfono';
                          final email = contact.emails?.isNotEmpty == true
                              ? contact.emails!.first.value
                              : '';

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.green,
                                child: Text(
                                  displayName.isNotEmpty
                                      ? displayName[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text(
                                displayName,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.phone, size: 14, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          phone ?? 'Sin teléfono',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (email != null && email.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(Icons.email, size: 14, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            email,
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                // Mostrar detalles del contacto
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: Text(displayName),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        if (phone != null)
                                          Text('Teléfono: $phone'),
                                        if (email != null && email.isNotEmpty)
                                          Text('Email: $email'),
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
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
