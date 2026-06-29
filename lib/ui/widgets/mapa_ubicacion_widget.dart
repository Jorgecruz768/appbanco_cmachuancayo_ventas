import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../ui/theme/app_theme.dart';

class MapaUbicacionWidget extends StatelessWidget {
  final double? latitud;
  final double? longitud;
  final String direccion;
  final double? latitudAsesor;
  final double? longitudAsesor;

  const MapaUbicacionWidget({
    super.key,
    required this.latitud,
    required this.longitud,
    required this.direccion,
    this.latitudAsesor,
    this.longitudAsesor,
  });

  bool get tieneCoordenadas =>
      latitud != null && longitud != null && latitud!.abs() <= 90 && longitud!.abs() <= 180;

  Future<void> _abrirRuta() async {
    if (!tieneCoordenadas) return;
    final dest = '$latitud,$longitud';
    Uri uri;
    if (latitudAsesor != null && longitudAsesor != null) {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&origin=$latitudAsesor,$longitudAsesor&destination=$dest&travelmode=driving',
      );
    } else {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$dest&travelmode=driving',
      );
    }
    // Intentar abrir en la app externa (Google Maps si está instalado)
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    // Fallback: abrir en el navegador del sistema si falla
    if (!launched) {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.grisMedio,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.location_on, color: AppTheme.rojo, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Ubicación de visita',
                      style: TextStyle(
                        color: AppTheme.blanco,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  direccion.isNotEmpty ? direccion : 'Sin dirección registrada',
                  style: const TextStyle(color: AppTheme.grisTexto, fontSize: 13, height: 1.4),
                ),
                if (tieneCoordenadas)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Coordenadas: ${latitud!.toStringAsFixed(6)}, ${longitud!.toStringAsFixed(6)}',
                      style: const TextStyle(color: AppTheme.grisTexto, fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
          if (tieneCoordenadas)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(11)),
              child: SizedBox(
                height: 220,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(latitud!, longitud!),
                    initialZoom: 16,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.cajahuancayo.ventas',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(latitud!, longitud!),
                          width: 44,
                          height: 44,
                          child: const Icon(Icons.person_pin_circle, color: AppTheme.rojo, size: 40),
                        ),
                        if (latitudAsesor != null && longitudAsesor != null)
                          Marker(
                            point: LatLng(latitudAsesor!, longitudAsesor!),
                            width: 40,
                            height: 40,
                            child: const Icon(Icons.my_location, color: Colors.blue, size: 36),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              height: 120,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppTheme.grisOscuro,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(11)),
              ),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'El cliente aún no registró coordenadas GPS.\nUse la dirección textual para orientarse.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              onPressed: tieneCoordenadas ? _abrirRuta : null,
              icon: const Icon(Icons.directions, size: 18),
              label: const Text('Abrir ruta en Google Maps'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.rojo,
                foregroundColor: AppTheme.blanco,
                disabledBackgroundColor: Colors.grey.shade700,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
