import 'package:flutter/material.dart';

class ClienteCartera {
  final String nombre;
  final String tipoGestion;
  final String estado;
  final String dni;
  final String distrito;
  final double monto;

  ClienteCartera({
    required this.nombre,
    required this.tipoGestion,
    required this.estado,
    required this.dni,
    required this.distrito,
    required this.monto,
  });
}

class CarteraViewModel extends ChangeNotifier {
  final String nombreOficial = 'Luis Alberto Ríos Pariona';
  final String codigoOficial = 'OC-2024-081';
  final String fechaHoy = '14/05/2026';

  final List<ClienteCartera> clientes = [
    ClienteCartera(
      nombre: 'María Elena Quispe Huanca',
      tipoGestion: 'Renovación',
      estado: 'Pendiente',
      dni: '42318756',
      distrito: 'El Tambo',
      monto: 8500.00,
    ),
    ClienteCartera(
      nombre: 'Roberto Carlos Lazo Poma',
      tipoGestion: 'Nuevo',
      estado: 'Pendiente',
      dni: '71234890',
      distrito: 'Huancayo',
      monto: 5000.00,
    ),
    ClienteCartera(
      nombre: 'Ana Rosa Ccanto Vilca',
      tipoGestion: 'Cobranza',
      estado: 'Visitado',
      dni: '63547821',
      distrito: 'Chilca',
      monto: 2300.00,
    ),
    ClienteCartera(
      nombre: 'Pedro Jesús Munive Torres',
      tipoGestion: 'Renovación',
      estado: 'Visitado',
      dni: '48921034',
      distrito: 'Sapallanga',
      monto: 12000.00,
    ),
    ClienteCartera(
      nombre: 'Carmen Luz Flores Arroyo',
      tipoGestion: 'Nuevo',
      estado: 'Pendiente',
      dni: '55678341',
      distrito: 'Pilcomayo',
      monto: 7500.00,
    ),
  ];

  int get totalVisitas => clientes.length;
  int get visitados => clientes.where((c) => c.estado == 'Visitado').length;
  int get pendientes => clientes.where((c) => c.estado == 'Pendiente').length;
}