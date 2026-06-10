import 'package:flutter/material.dart';
import '../../viewmodel/documentos_viewmodel.dart';
import '../../ui/theme/app_theme.dart';
import '../home/transmision_screen.dart';

class DocumentosScreen extends StatefulWidget {
  final String solicitudId;
  final String clienteNombre;  // ← NUEVO
  const DocumentosScreen({
    super.key, 
    required this.solicitudId,
    required this.clienteNombre,  // ← NUEVO
  });

  @override
  State<DocumentosScreen> createState() => _DocumentosScreenState();
}

class _DocumentosScreenState extends State<DocumentosScreen> {
  final DocumentosViewModel _viewModel = DocumentosViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.solicitudId = widget.solicitudId;
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  void _mostrarOpciones(Documento doc) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.grisMedio,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              doc.label,
              style: const TextStyle(
                color: AppTheme.blanco,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppTheme.rojo),
              title: const Text(
                'Tomar foto',
                style: TextStyle(color: AppTheme.blanco),
              ),
              onTap: () {
                Navigator.pop(context);
                _viewModel.capturarDocumento(doc, true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppTheme.rojo),
              title: const Text(
                'Elegir de galería',
                style: TextStyle(color: AppTheme.blanco),
              ),
              onTap: () {
                Navigator.pop(context);
                _viewModel.capturarDocumento(doc, false);
              },
            ),
            if (doc.archivo != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text(
                  'Eliminar foto',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _viewModel.eliminarDocumento(doc);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      appBar: AppBar(
        backgroundColor: AppTheme.grisOscuro,
        title: const Text(
          'Documentos',
          style: TextStyle(
            color: AppTheme.blanco,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.blanco),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        children: [
          // --- Progreso ---
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.grisMedio,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Documentos obligatorios',
                      style: TextStyle(
                        color: AppTheme.blanco,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${_viewModel.documentos.where((d) => d.obligatorio && d.subido).length} / ${_viewModel.documentos.where((d) => d.obligatorio).length}',
                      style: const TextStyle(
                        color: AppTheme.rojo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _viewModel.documentos
                          .where((d) => d.obligatorio)
                          .isEmpty
                      ? 0
                      : _viewModel.documentos
                              .where((d) => d.obligatorio && d.subido)
                              .length /
                          _viewModel.documentos
                              .where((d) => d.obligatorio)
                              .length,
                  backgroundColor: Colors.grey[800],
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppTheme.rojo),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),

          // --- Lista documentos ---
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _viewModel.documentos.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final doc = _viewModel.documentos[index];
                return GestureDetector(
                  onTap: () => _mostrarOpciones(doc),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.grisMedio,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: doc.colorEstado.withOpacity(0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        // --- Miniatura o ícono ---
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: AppTheme.grisOscuro,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: doc.archivo != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    doc.archivo!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Icon(
                                  Icons.add_photo_alternate,
                                  color: doc.colorEstado,
                                  size: 30,
                                ),
                        ),
                        const SizedBox(width: 16),

                        // --- Info ---
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    doc.label,
                                    style: const TextStyle(
                                      color: AppTheme.blanco,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  if (doc.obligatorio) ...[
                                    const SizedBox(width: 6),
                                    const Text(
                                      '*',
                                      style: TextStyle(
                                        color: AppTheme.rojo,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      doc.colorEstado.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: doc.subiendo
                                    ? const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 12,
                                            height: 12,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.blue,
                                            ),
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            'Subiendo...',
                                            style: TextStyle(
                                              color: Colors.blue,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Text(
                                        doc.estado,
                                        style: TextStyle(
                                          color: doc.colorEstado,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),

                        // --- Ícono acción ---
                        Icon(
                          doc.subido
                              ? Icons.check_circle
                              : Icons.camera_alt,
                          color: doc.colorEstado,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // --- Error ---
          if (_viewModel.errorMensaje != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.red.withOpacity(0.2),
              child: Text(
                _viewModel.errorMensaje!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),

          // --- Botón enviar solicitud ---
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _viewModel.todosObligatoriosListos
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TransmisionScreen(
                              solicitudId: _viewModel.solicitudId!,
                              clienteNombre: widget.clienteNombre,  // ← CAMBIADO
                            ),
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.send),
                label: const Text(
                  'Enviar Solicitud Completa',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.rojo,
                  foregroundColor: AppTheme.blanco,
                  disabledBackgroundColor: Colors.grey[700],
                  disabledForegroundColor: Colors.grey[500],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}