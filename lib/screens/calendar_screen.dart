import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_calendar/device_calendar.dart';

/// Pantalla que demuestra el uso de permisos de Calendario
/// Permite leer eventos del calendario y crear nuevos eventos
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final DeviceCalendarPlugin _deviceCalendarPlugin = DeviceCalendarPlugin();
  List<Event> _events = [];
  bool _hasPermission = false;
  String _statusMessage = 'Presiona el botón para solicitar permisos';

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  /// Verifica si ya tenemos el permiso de calendario
  Future<void> _checkPermission() async {
    final status = await Permission.calendarFullAccess.status;
    setState(() {
      _hasPermission = status.isGranted;
      if (_hasPermission) {
        _statusMessage = 'Permiso de calendario concedido';
      }
    });
  }

  /// Solicita permisos de calendario al usuario
  Future<void> _requestPermission() async {
    setState(() {
      _statusMessage = 'Solicitando permiso...';
    });

    final status = await Permission.calendarFullAccess.request();

    setState(() {
      _hasPermission = status.isGranted;
      if (status.isGranted) {
        _statusMessage = 'Permiso concedido';
      } else if (status.isDenied) {
        _statusMessage = 'Permiso denegado';
      } else if (status.isPermanentlyDenied) {
        _statusMessage = 'Permiso denegado permanentemente. Ve a Configuración';
      }
    });

    if (status.isPermanentlyDenied) {
      // Abre la configuración de la aplicación
      await openAppSettings();
    }
  }

  /// Lee los eventos del calendario
  Future<void> _readCalendarEvents() async {
    if (!_hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Necesitas conceder permisos primero')),
      );
      return;
    }

    setState(() {
      _statusMessage = 'Leyendo eventos del calendario...';
    });

    try {
      // Obtener calendarios disponibles
      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
      
      if (calendarsResult.isSuccess && calendarsResult.data != null) {
        List<Event> allEvents = [];
        
        // Leer eventos de todos los calendarios
        for (var calendar in calendarsResult.data!) {
          final startDate = DateTime.now().subtract(const Duration(days: 30));
          final endDate = DateTime.now().add(const Duration(days: 30));
          
          final eventsResult = await _deviceCalendarPlugin.retrieveEvents(
            calendar.id,
            RetrieveEventsParams(startDate: startDate, endDate: endDate),
          );
          
          if (eventsResult.isSuccess && eventsResult.data != null) {
            allEvents.addAll(eventsResult.data!);
          }
        }
        
        setState(() {
          _events = allEvents;
          _statusMessage = 'Encontrados ${allEvents.length} eventos';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error al leer eventos: $e';
      });
    }
  }

  /// Crea un nuevo evento en el calendario
  Future<void> _createCalendarEvent() async {
    if (!_hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Necesitas conceder permisos primero')),
      );
      return;
    }

    setState(() {
      _statusMessage = 'Creando evento...';
    });

    try {
      // Obtener el primer calendario disponible
      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
      
      if (calendarsResult.isSuccess && 
          calendarsResult.data != null && 
          calendarsResult.data!.isNotEmpty) {
        
        final calendar = calendarsResult.data!.first;
        
        // Crear un evento de prueba
        final event = Event(
          calendar.id,
          title: 'Evento de Prueba Flutter',
          description: 'Este evento fue creado desde la app de permisos',
          start: TZDateTime.now(local).add(const Duration(days: 1)),
          end: TZDateTime.now(local).add(const Duration(days: 1, hours: 1)),
        );
        
        final createEventResult = await _deviceCalendarPlugin.createOrUpdateEvent(event);
        
        if (createEventResult?.isSuccess == true) {
          setState(() {
            _statusMessage = 'Evento creado exitosamente';
          });
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Evento creado en el calendario'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error al crear evento: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permisos de Calendario'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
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
            const SizedBox(height: 20),

            // Botón para solicitar permisos
            ElevatedButton.icon(
              onPressed: _requestPermission,
              icon: const Icon(Icons.security),
              label: const Text('Solicitar Permisos'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            // Botón para leer eventos
            ElevatedButton.icon(
              onPressed: _hasPermission ? _readCalendarEvents : null,
              icon: const Icon(Icons.event),
              label: const Text('Leer Eventos del Calendario'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),

            // Botón para crear evento
            ElevatedButton.icon(
              onPressed: _hasPermission ? _createCalendarEvent : null,
              icon: const Icon(Icons.add_circle),
              label: const Text('Crear Evento de Prueba'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 20),

            // Lista de eventos
            const Text(
              'Eventos encontrados:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _events.isEmpty
                  ? const Center(
                      child: Text('No hay eventos para mostrar'),
                    )
                  : ListView.builder(
                      itemCount: _events.length,
                      itemBuilder: (context, index) {
                        final event = _events[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.event, color: Colors.deepPurple),
                            title: Text(event.title ?? 'Sin título'),
                            subtitle: Text(
                              event.description ?? 'Sin descripción',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Text(
                              event.start != null
                                  ? '${event.start!.day}/${event.start!.month}'
                                  : '',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
