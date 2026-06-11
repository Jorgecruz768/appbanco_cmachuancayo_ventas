import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SolicitudViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  // --- Control de pasos ---
  int pasoActual = 0;

  String? solicitudId;
  // --- PASO 1: Datos del solicitante ---
  String nombres = '';
  String apellidos = '';
  String documento = '';
  String fechaNacimiento = '';
  String estadoCivil = 'Soltero';
  String gradoInstruccion = 'Secundaria';
  String telefono = '';
  String email = '';

  // --- PASO 2: Datos del negocio ---
  String tipoNegocio = 'Comercio';
  String nombreNegocio = '';
  String direccionNegocio = '';
  int antiguedadMeses = 6;
  double ingresosEstimados = 0;
  double gastosMensuales = 0;
  double patrimonioEstimado = 0;
  String destinoCredito = '';

  // --- PASO 3: Condiciones del crédito ---
  double montoSolicitado = 5000;
  int plazoMeses = 12;
  String moneda = 'PEN';
  String tipoCuota = 'mensual';
  String garantia = 'sin_garantia';
  final double tea = 42.0;

  // --- Estado ---
  bool isLoading = false;
  String? errorMensaje;
  String? numeroExpediente;
  bool enviado = false;


  // --- Listas opciones ---
  final List<String> estadosCiviles = [
    'Soltero', 'Casado', 'Conviviente', 'Divorciado', 'Viudo'
  ];
  final List<String> gradosInstruccion = [
    'Primaria', 'Secundaria', 'Técnico', 'Universitario'
  ];
  final List<String> tiposNegocio = [
    'Comercio', 'Servicios', 'Producción', 'Agropecuario'
  ];
  final List<int> plazosDisponibles = [3, 6, 12, 18, 24, 36, 48, 60];
  final List<String> tiposCuota = ['mensual', 'quincenal', 'semanal'];
  final List<String> garantias = [
    'sin_garantia', 'aval', 'hipotecaria', 'prendaria'
  ];

  // --- Simulador de cuota (Fórmula francesa CORRECTA) ---
  double get cuotaMensual {
    if (montoSolicitado <= 0 || plazoMeses <= 0) return 0;
    
    // Tasa mensual a partir de TEA
    final tasaMensual = pow(1 + tea / 100, 1 / 12) - 1;
    
    // Fórmula francesa: M = P * (i * (1 + i)^n) / ((1 + i)^n - 1)
    final factor = pow(1 + tasaMensual, plazoMeses);
    final cuota = montoSolicitado * tasaMensual * factor / (factor - 1);
    
    return cuota;
  }

  double get totalPagar => cuotaMensual * plazoMeses;
  double get costoFinanciero => totalPagar - montoSolicitado;

  // --- Validaciones por paso ---
  bool validarPaso1() {
    if (nombres.isEmpty || apellidos.isEmpty) {
      errorMensaje = 'Nombres y apellidos son obligatorios';
      notifyListeners();
      return false;
    }
    if (documento.length != 8) {
      errorMensaje = 'El DNI debe tener 8 dígitos';
      notifyListeners();
      return false;
    }
    if (telefono.length != 9) {
      errorMensaje = 'El teléfono debe tener 9 dígitos';
      notifyListeners();
      return false;
    }
    return true;
  }

  bool validarPaso2() {
    if (nombreNegocio.isEmpty || direccionNegocio.isEmpty) {
      errorMensaje = 'Nombre y dirección del negocio son obligatorios';
      notifyListeners();
      return false;
    }
    if (ingresosEstimados <= 0) {
      errorMensaje = 'Los ingresos deben ser mayores a cero';
      notifyListeners();
      return false;
    }
    if (antiguedadMeses < 6) {
      errorMensaje = 'El negocio debe tener mínimo 6 meses';
      notifyListeners();
      return false;
    }
    return true;
  }

  void avanzarPaso() {
    bool valido = false;
    switch (pasoActual) {
      case 0:
        valido = validarPaso1();
        break;
      case 1:
        valido = validarPaso2();
        break;
      case 2:
        valido = true;
        break;
      default:
        valido = true;
    }
    if (valido) {
      errorMensaje = null;
      pasoActual++;
      notifyListeners();
    }
  }

  void retrocederPaso() {
    if (pasoActual > 0) {
      pasoActual--;
      errorMensaje = null;
      notifyListeners();
    }
  }

  Future<void> enviarSolicitud() async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      final asesor = await _supabase
          .from('asesores_negocio')
          .select('id, agencia_id')
          .eq('user_id', user.id)
          .single();

      // ------------------------------------------------------------------
      // 1. Crear o buscar el cliente usando los datos del paso 1
      // ------------------------------------------------------------------
      String clienteId;
      final clienteExistente = await _supabase
          .from('clientes')
          .select('id')
          .eq('numero_documento', documento)
          .maybeSingle();

      if (clienteExistente != null) {
        clienteId = clienteExistente['id'];
      } else {
        // Insertar nuevo cliente
        final nuevoCliente = await _supabase.from('clientes').insert({
          'numero_documento': documento,
          'tipo_documento': 'DNI',
          'nombres': nombres,
          'apellidos': apellidos,
          'fecha_nacimiento': fechaNacimiento.isNotEmpty ? fechaNacimiento : null,
          'estado_civil': estadoCivil,
          'telefono': telefono,
          'email': email.isNotEmpty ? email : null,
          'direccion': direccionNegocio, // dirección del negocio
          'tipo_negocio': tipoNegocio,
          'nombre_negocio': nombreNegocio,
          'antiguedad_negocio_meses': antiguedadMeses,
          'ingresos_estimados': ingresosEstimados,
          'calificacion_sbs': 'Normal',
        }).select();
        clienteId = nuevoCliente[0]['id'];
      }

      // ------------------------------------------------------------------
      // 2. Generar número de expediente
      // ------------------------------------------------------------------
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final expNum = 'EXP-${timestamp.toString().substring(7)}';

      // ------------------------------------------------------------------
      // 3. Insertar la solicitud con el clienteId real
      // ------------------------------------------------------------------
      final response = await _supabase.from('solicitudes_credito').insert({
        'numero_expediente': expNum,
        'asesor_id': asesor['id'],
        'agencia_id': asesor['agencia_id'],
        'cliente_id': clienteId,      // <-- AHORA SÍ VINCULADO
        'tipo_negocio': tipoNegocio,
        'nombre_negocio': nombreNegocio,
        'antiguedad_negocio_meses': antiguedadMeses,
        'ingresos_estimados': ingresosEstimados,
        'gastos_mensuales': gastosMensuales,
        'patrimonio_estimado': patrimonioEstimado,
        'monto_solicitado': montoSolicitado,
        'plazo_meses': plazoMeses,
        'moneda': moneda,
        'tipo_cuota': tipoCuota,
        'garantia': garantia,
        'destino_credito': destinoCredito,
        'cuota_estimada': cuotaMensual,
        'tea_referencial': tea,
        'estado': 'recibido_comite',   // estado acorde a la transmisión
      }).select();

      solicitudId = response[0]['id'];
      numeroExpediente = expNum;
      enviado = true;
      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al enviar: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  void limpiar() {
    pasoActual = 0;
    nombres = '';
    apellidos = '';
    documento = '';
    telefono = '';
    email = '';
    nombreNegocio = '';
    direccionNegocio = '';
    ingresosEstimados = 0;
    gastosMensuales = 0;
    montoSolicitado = 5000;
    plazoMeses = 12;
    destinoCredito = '';
    numeroExpediente = null;
    enviado = false;
    errorMensaje = null;
    notifyListeners();
  }
}