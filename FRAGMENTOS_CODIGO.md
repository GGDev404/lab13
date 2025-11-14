# FRAGMENTOS DE CÓDIGO EXPLICADOS
# Para incluir en el documento Word

---

## 1. CALENDARIO - Fragmentos Importantes

### 1.1 Verificar y Solicitar Permisos

```dart
// Verificar estado del permiso de calendario
Future<void> _checkPermission() async {
  final status = await Permission.calendar.status;
  setState(() {
    _hasPermission = status.isGranted;
    if (_hasPermission) {
      _statusMessage = 'Permiso de calendario concedido';
    }
  });
}

// Solicitar permiso al usuario
Future<void> _requestPermission() async {
  setState(() {
    _statusMessage = 'Solicitando permiso...';
  });

  final status = await Permission.calendar.request();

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

  // Si está denegado permanentemente, abrir configuración
  if (status.isPermanentlyDenied) {
    await openAppSettings();
  }
}
```

**Explicación**:
- `Permission.calendar.status`: Obtiene el estado actual del permiso
- `Permission.calendar.request()`: Muestra el diálogo de Android para solicitar el permiso
- `openAppSettings()`: Abre la configuración de la app si el permiso está denegado permanentemente
- `setState()`: Actualiza la UI con el nuevo estado

---

### 1.2 Leer Eventos del Calendario

```dart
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
```

**Explicación**:
- `retrieveCalendars()`: Obtiene la lista de calendarios del dispositivo
- `RetrieveEventsParams`: Define el rango de fechas para buscar eventos
- `retrieveEvents()`: Lee los eventos de un calendario específico
- Se itera por todos los calendarios para obtener todos los eventos
- El manejo de errores con try-catch asegura que la app no se cierre inesperadamente

---

### 1.3 Crear Evento

```dart
Future<void> _createCalendarEvent() async {
  if (!_hasPermission) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Necesitas conceder permisos primero')),
    );
    return;
  }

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
          _statusMessage = '✅ Evento creado exitosamente';
        });
      }
    }
  } catch (e) {
    setState(() {
      _statusMessage = 'Error al crear evento: $e';
    });
  }
}
```

**Explicación**:
- Se crea un objeto `Event` con título, descripción y fechas
- `TZDateTime.now(local)`: Fecha y hora actual con zona horaria
- `createOrUpdateEvent()`: Guarda el evento en el calendario
- El evento se programa para mañana con duración de 1 hora

---

## 2. CÁMARA - Fragmentos Importantes

### 2.1 Solicitar Permisos de Cámara

```dart
Future<void> _requestPermission() async {
  setState(() {
    _statusMessage = 'Solicitando permiso...';
  });

  final status = await Permission.camera.request();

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
    await openAppSettings();
  }
}
```

**Explicación**:
- Similar al proceso de calendario pero con `Permission.camera`
- Maneja todos los estados posibles del permiso
- Proporciona feedback claro al usuario

---

### 2.2 Tomar Foto con la Cámara

```dart
Future<void> _takePhoto() async {
  if (!_hasPermission) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Necesitas conceder permisos primero')),
    );
    return;
  }

  try {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1800,
      maxHeight: 1800,
      imageQuality: 85,
    );

    if (photo != null) {
      setState(() {
        _imageFile = photo;
        _statusMessage = '✅ Foto capturada exitosamente';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto capturada'),
          backgroundColor: Colors.green,
        ),
      );
    }
  } catch (e) {
    setState(() {
      _statusMessage = 'Error al tomar la foto: $e';
    });
  }
}
```

**Explicación**:
- `ImageSource.camera`: Indica que se usará la cámara (no la galería)
- `maxWidth` y `maxHeight`: Limitan el tamaño de la imagen
- `imageQuality`: Controla la compresión (85 = buena calidad, menor tamaño)
- El resultado es un `XFile` con la ruta de la imagen

---

### 2.3 Seleccionar de Galería

```dart
Future<void> _pickFromGallery() async {
  // Para la galería también necesitamos permiso
  final status = await Permission.photos.request();
  
  if (!status.isGranted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Necesitas conceder permisos de galería')),
    );
    return;
  }

  try {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1800,
      maxHeight: 1800,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _imageFile = image;
        _statusMessage = '✅ Imagen seleccionada de la galería';
      });
    }
  } catch (e) {
    setState(() {
      _statusMessage = 'Error al seleccionar imagen: $e';
    });
  }
}
```

**Explicación**:
- `ImageSource.gallery`: Abre el selector de imágenes del dispositivo
- `Permission.photos`: Permiso para acceder a las fotos almacenadas
- Mismo proceso que la cámara pero selecciona imágenes existentes

---

### 2.4 Mostrar Vista Previa

```dart
// En el Widget build()
if (_imageFile != null) ...[
  const Text(
    'Vista previa de la imagen:',
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  ),
  const SizedBox(height: 12),
  Card(
    elevation: 4,
    clipBehavior: Clip.antiAlias,
    child: Image.file(
      File(_imageFile!.path),
      fit: BoxFit.cover,
    ),
  ),
  FutureBuilder<int>(
    future: _imageFile!.length(),
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        final sizeInKb = (snapshot.data! / 1024).toStringAsFixed(2);
        return Text('Tamaño: $sizeInKb KB');
      }
      return const SizedBox.shrink();
    },
  ),
]
```

**Explicación**:
- `Image.file()`: Muestra la imagen desde el archivo local
- `FutureBuilder`: Calcula el tamaño del archivo de forma asíncrona
- Muestra información útil como el tamaño en KB

---

## 3. CONTACTOS - Fragmentos Importantes

### 3.1 Leer Contactos

```dart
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Se encontraron ${_contacts.length} contactos'),
        backgroundColor: Colors.green,
      ),
    );
  } catch (e) {
    setState(() {
      _isLoading = false;
      _statusMessage = 'Error al leer contactos: $e';
    });
  }
}
```

**Explicación**:
- `ContactsService.getContacts()`: Obtiene todos los contactos del dispositivo
- Retorna un `Iterable<Contact>` que se convierte a lista
- `_isLoading`: Muestra un indicador de carga mientras se leen los contactos
- Puede ser lento si hay muchos contactos

---

### 3.2 Crear Contacto

```dart
Future<void> _createContact() async {
  if (!_hasPermission) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Necesitas conceder permisos primero')),
    );
    return;
  }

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

    // Actualizar la lista de contactos
    await _readContacts();
  } catch (e) {
    setState(() {
      _statusMessage = 'Error al crear contacto: $e';
    });
  }
}
```

**Explicación**:
- `Contact`: Objeto con información del contacto
- `givenName`: Nombre
- `familyName`: Apellido
- `phones` y `emails`: Listas de `Item` con etiqueta y valor
- `addContact()`: Guarda el contacto en el dispositivo
- Después de crear, se vuelven a leer los contactos para actualizar la lista

---

### 3.3 Buscar Contactos

```dart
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
```

**Explicación**:
- `getContacts(query: query)`: Busca contactos que coincidan con el query
- Busca en nombre, apellido, teléfono, email, etc.
- Más eficiente que obtener todos y filtrar manualmente

---

### 3.4 Mostrar Lista de Contactos

```dart
ListView.builder(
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
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green,
          child: Text(
            displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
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
                Text(phone ?? 'Sin teléfono'),
              ],
            ),
            if (email != null && email.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.email, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(email),
                ],
              ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  },
)
```

**Explicación**:
- `ListView.builder`: Construye la lista de forma eficiente
- `CircleAvatar`: Muestra la inicial del nombre
- Verifica que los datos existan antes de mostrarlos (`??` operator)
- Muestra teléfono y email con iconos

---

## 4. NAVEGACIÓN - main.dart

### 4.1 Navegación entre Pantallas

```dart
ElevatedButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CalendarScreen(),
      ),
    );
  },
  icon: const Icon(Icons.event),
  label: const Text('Calendario'),
)
```

**Explicación**:
- `Navigator.push()`: Navega a una nueva pantalla
- `MaterialPageRoute`: Define la transición y la pantalla destino
- `builder`: Función que crea la pantalla
- Para regresar, el usuario presiona el botón de "atrás"

---

## 5. MEJORES PRÁCTICAS IMPLEMENTADAS

### 5.1 Verificar Permisos Antes de Usar

```dart
if (!_hasPermission) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Necesitas conceder permisos primero')),
  );
  return;
}
```

### 5.2 Manejo de Errores

```dart
try {
  // Código que puede fallar
} catch (e) {
  setState(() {
    _statusMessage = 'Error: $e';
  });
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Error: $e'),
      backgroundColor: Colors.red,
    ),
  );
}
```

### 5.3 Feedback Visual

```dart
setState(() {
  _statusMessage = 'Procesando...';
  _isLoading = true;
});

// Operación

setState(() {
  _statusMessage = '✅ Completado';
  _isLoading = false;
});
```

---

## NOTAS IMPORTANTES

1. **Siempre verificar el estado del permiso antes de usarlo**
2. **Manejar todos los estados posibles**: granted, denied, permanentlyDenied
3. **Proporcionar feedback claro al usuario**
4. **Usar try-catch para operaciones que pueden fallar**
5. **Actualizar la UI con setState()**
6. **Mostrar indicadores de carga para operaciones lentas**

---

Estos fragmentos están listos para copiar al documento Word con sus explicaciones.
