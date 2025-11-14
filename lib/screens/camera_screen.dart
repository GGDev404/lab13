import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';

/// Pantalla que demuestra el uso de permisos de Cámara
/// Permite tomar fotos y seleccionar desde la galería
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;
  bool _hasPermission = false;
  String _statusMessage = 'Presiona el botón para solicitar permisos';

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  /// Verifica si ya tenemos el permiso de cámara
  Future<void> _checkPermission() async {
    final status = await Permission.camera.status;
    setState(() {
      _hasPermission = status.isGranted;
      if (_hasPermission) {
        _statusMessage = 'Permiso de cámara concedido';
      }
    });
  }

  /// Solicita permisos de cámara al usuario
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
      // Abre la configuración de la aplicación
      await openAppSettings();
    }
  }

  /// Toma una foto con la cámara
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

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Foto capturada'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error al tomar la foto: $e';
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

  /// Selecciona una imagen de la galería
  Future<void> _pickFromGallery() async {
    // Para la galería también necesitamos permiso en algunas versiones de Android
    final status = await Permission.photos.request();
    
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Necesitas conceder permisos de galería')),
        );
      }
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

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Imagen seleccionada'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error al seleccionar imagen: $e';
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

  /// Elimina la imagen actual
  void _clearImage() {
    setState(() {
      _imageFile = null;
      _statusMessage = 'Imagen eliminada';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permisos de Cámara'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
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
              label: const Text('Solicitar Permisos de Cámara'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            // Botón para tomar foto
            ElevatedButton.icon(
              onPressed: _hasPermission ? _takePhoto : null,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Tomar Foto'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),

            // Botón para seleccionar de galería
            ElevatedButton.icon(
              onPressed: _pickFromGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text('Seleccionar de Galería'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),

            // Botón para limpiar imagen
            if (_imageFile != null)
              ElevatedButton.icon(
                onPressed: _clearImage,
                icon: const Icon(Icons.delete),
                label: const Text('Eliminar Imagen'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            const SizedBox(height: 20),

            // Visualización de la imagen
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
              const SizedBox(height: 12),
              Text(
                'Ruta: ${_imageFile!.path}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              FutureBuilder<int>(
                future: _imageFile!.length(),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final sizeInKb = (snapshot.data! / 1024).toStringAsFixed(2);
                    return Text(
                      'Tamaño: $sizeInKb KB',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ] else ...[
              const SizedBox(height: 20),
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No hay imagen seleccionada',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Toma una foto o selecciona de la galería',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
