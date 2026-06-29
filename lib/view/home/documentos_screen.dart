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
            if (doc.archivo != null) ...[
              ListTile(
                leading: const Icon(Icons.visibility, color: Colors.blue),
                title: const Text(
                  'Revisar (Previsualizar)',
                  style: TextStyle(color: AppTheme.blanco),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _mostrarPreview(doc);
                },
              ),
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
          ],
        ),
      ),
    );
  }

  void _mostrarPreview(Documento doc) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppTheme.grisOscuro,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(doc.label, style: const TextStyle(color: AppTheme.blanco)),
              leading: IconButton(
                icon: const Icon(Icons.close, color: AppTheme.blanco),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            if (doc.archivo != null)
              Container(
                constraints: const BoxConstraints(maxHeight: 400),
                child: Image.file(doc.archivo!, fit: BoxFit.contain),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (doc.nitidez != null)
                    Text(
                      'Nitidez validada: ${doc.nitidez}',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                  if (doc.tamanioComprimido != null)
                    Text(
                      'Tamaño comprimido: ${doc.tamanioComprimido}',
                      style: const TextStyle(color: AppTheme.grisTexto, fontSize: 13),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _mostrarOpciones(doc);
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reemplazar'),
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.rojo),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _viewModel.eliminarDocumento(doc);
                        },
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text('Eliminar', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _mostrarDialogoSalida(BuildContext context) async {
    final haySubiendo = _viewModel.documentos.any((d) => d.subiendo);
    final hayCapturas = _viewModel.documentos.any((d) => d.archivo != null && !d.subido);
    
    if (!haySubiendo && !hayCapturas) {
      // No hay nada pendiente, salir libremente
      if (mounted) Navigator.of(context).pop();
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppTheme.grisMedio,
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text('Salir de Documentos', style: TextStyle(color: AppTheme.blanco, fontSize: 17)),
          ],
        ),
        content: Text(
          haySubiendo
            ? 'Hay documentos en proceso de subida. Si sales ahora se cancelarán.'
            : 'Tienes fotos capturadas que aún no se han subido. Se perderán si sales.',
          style: const TextStyle(color: AppTheme.grisTexto, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Quedarme', style: TextStyle(color: AppTheme.grisTexto)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Salir sin guardar', style: TextStyle(color: AppTheme.blanco)),
          ),
        ],
      ),
    );
    final nav = Navigator.of(context);
    if (confirmar == true && mounted) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _mostrarDialogoSalida(context);
      },
      child: Scaffold(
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
            onPressed: () => _mostrarDialogoSalida(context),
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
              separatorBuilder: (_, _i) => const SizedBox(height: 12),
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
                        color: doc.colorEstado.withValues(alpha: 0.5),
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
                              doc.subiendo
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const SizedBox(
                                          width: 12,
                                          height: 12,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.blue,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          doc.estadoProceso ?? 'Subiendo...',
                                          style: const TextStyle(
                                            color: Colors.blue,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: doc.colorEstado.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            doc.estado,
                                            style: TextStyle(
                                              color: doc.colorEstado,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        if (doc.subido && (doc.nitidez != null || doc.tamanioComprimido != null)) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            'Nitidez: ${doc.nitidez ?? "OK"} · ${doc.tamanioComprimido ?? ""}',
                                            style: const TextStyle(
                                              color: AppTheme.grisTexto,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ],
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
              color: Colors.red.withValues(alpha: 0.2),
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
          ),          // closes Column (body)
        ),            // closes Scaffold (child: Scaffold)
      );              // closes PopScope
  }
}