# Integración App Clientes — Caja Huancayo Ventas

Documento de referencia para el proyecto **app clientes** (solicitud de crédito desde el lado del cliente). Debe implementarse de forma consistente con el portal de **asesores/operadores** y el **comité web** de este repositorio (`appbanco_cmachuancayo_ventas`).

---

## 1. Objetivo

Cuando un **cliente** solicita una visita o crédito desde su app:

1. Registra **dirección de visita** y **coordenadas GPS** (latitud/longitud).
2. Crea una fila en `solicitudes_credito` con estado inicial acordado.
3. Un **operador** la toma desde la bandeja, visita al cliente usando el mapa, confirma reunión y completa el expediente.
4. Si el operador **no** logra reunirse, la solicitud queda **cerrada** y solo el cliente puede iniciar una nueva.

---

## 2. Base de datos compartida (Supabase)

Proyecto: **`appbanco-cmachuancayo`** (mismo que ventas).

### 2.1 Migración requerida

Ejecutar en Supabase SQL Editor el archivo:

`supabase_migrations/05_prioridad_ubicacion_visita.sql`

Campos nuevos en `solicitudes_credito`:

| Campo | Tipo | Descripción |
|--------|------|-------------|
| `prioridad_etiqueta` | `text` | `normal` \| `media` \| `alta` — la asigna el **operador** al trabajar el expediente |
| `direccion_visita` | `text` | Dirección escrita por el **cliente** para la visita |
| `latitud` | `float8` | Latitud GPS al crear la solicitud |
| `longitud` | `float8` | Longitud GPS al crear la solicitud |
| `visita_confirmada` | `boolean` | `null` pendiente, `true` reunión OK, `false` cierre sin visita |
| `visita_confirmada_at` | `timestamptz` | Momento de confirmación o cierre |
| `motivo_cierre_visita` | `text` | Texto cuando `visita_confirmada = false` |

### 2.2 Estado de solicitud desde app clientes

Al crear la solicitud desde la app clientes, usar:

```text
estado = 'solicitada_cliente'
```

(o `enviado` si ya existe ese valor en el proyecto clientes — ventas acepta ambos en bandeja).

**Importante:** `asesor_id` debe ser **`NULL`** hasta que un operador pulse **Atender** en la app ventas.

### 2.3 Payload mínimo al insertar (app clientes)

```json
{
  "numero_expediente": "EXP-CLIENTE-{timestamp}",
  "asesor_id": null,
  "agencia_id": 1,
  "cliente_id": "<uuid del cliente autenticado o creado>",
  "monto_solicitado": 8500.00,
  "plazo_meses": 12,
  "moneda": "PEN",
  "tipo_cuota": "mensual",
  "garantia": "sin_garantia",
  "destino_credito": "Texto libre del cliente",
  "estado": "solicitada_cliente",
  "direccion_visita": "Jr. Ejemplo 123, Huancayo",
  "latitud": -12.046374,
  "longitud": -75.323221,
  "prioridad_etiqueta": "normal"
}
```

Campos opcionales al inicio (los completa el operador): `tipo_negocio`, `nombre_negocio`, `ingresos_estimados`, `firma_digital_url`, documentos, buró.

### 2.4 Tabla `clientes`

Mantener sincronizado:

- `direccion` — puede ser la misma que `direccion_visita` o la del domicilio fiscal.
- `telefono`, `nombres`, `apellidos`, `numero_documento`.

---

## 3. Flujo operador (app ventas — ya implementado)

```
Cliente crea solicitud (solicitada_cliente + GPS)
        ↓
Operador: Mis Solicitudes → Bandeja Clientes → Atender
        ↓
estado → borrador, asesor_id asignado
        ↓
Wizard solicitud:
  Paso 1 Solicitante
  Paso 2 Negocio
  Paso 3 Visita (mapa + confirmación Sí/No)   ← usa lat/lng del cliente
  Paso 4 Crédito
  Paso 5 Confirmar / buró / documentos / comité
```

### 3.1 Prioridad (operador)

En todo el wizard hay chips **Normal / Media / Alta**. Se guardan en `prioridad_etiqueta` al:

- Guardar borrador (botón o diálogo al salir).
- Confirmar visita exitosa.

### 3.2 Visita

- **Sí, me reuní** → `visita_confirmada = true`, continúa el flujo.
- **No pude reunirme** → `estado = 'cerrada_sin_visita'`, `visita_confirmada = false`, expediente **bloqueado**.
- No se puede reabrir desde ventas; el cliente debe crear **nueva** solicitud.

### 3.3 Mapa

- Muestra marcador del cliente (`latitud`, `longitud`).
- Opcional: ubicación actual del asesor (GPS).
- Botón **Abrir ruta en Google Maps**.

---

## 4. Qué debe implementar la app clientes

### 4.1 Pantalla de solicitud de visita/crédito

1. Formulario: monto deseado, plazo, destino, datos personales.
2. Campo **dirección** (texto, obligatorio).
3. Botón **Usar mi ubicación actual**:
   - Permisos GPS (Android/iOS).
   - Guardar `latitud` y `longitud` en el insert.
4. Validar que las coordenadas estén en Perú (opcional, rango aproximado lat -18..0, lng -84..-68).

### 4.2 Permisos móviles sugeridos

**Android** (`AndroidManifest.xml`):

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

**iOS** (`Info.plist`):

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Necesitamos su ubicación para que un asesor pueda visitarle.</string>
```

### 4.3 Consulta de estado

El cliente puede consultar su solicitud por `cliente_id` o `numero_expediente`:

| Estado | Significado para el cliente |
|--------|----------------------------|
| `solicitada_cliente` | En espera de asignación a un asesor |
| `borrador` | Un asesor está completando su expediente |
| `cerrada_sin_visita` | Visita no concretada; puede solicitar de nuevo |
| `recibido_comite` | En revisión del comité |
| `aprobado` / `rechazado` / `desembolsado` | Resolución final |

### 4.4 Nueva solicitud tras cierre

Si `estado = 'cerrada_sin_visita'`:

- Mostrar mensaje: *“No fue posible concretar la visita. Puede enviar una nueva solicitud.”*
- Insertar **nuevo** registro (nuevo `numero_expediente`), no reutilizar el ID anterior.

### 4.5 RLS / seguridad (recomendado)

- Cliente autenticado solo puede **insertar** solicitudes con su `cliente_id`.
- Cliente solo **lee** solicitudes donde `cliente_id = auth.uid()` mapeado.
- Solo operadores/comité actualizan estados avanzados.

---

## 5. Comité web (`core_web`)

El administrador ve en la revisión de expediente:

- Prioridad (`prioridad_etiqueta`).
- Mapa embebido con `direccion_visita`, `latitud`, `longitud`.
- Documentos, buró, firma (ya implementado).

No requiere cambios adicionales en app clientes más allá de enviar los campos GPS.

---

## 6. Checklist de prueba integrada

- [ ] Cliente crea solicitud con dirección + GPS → aparece en **Bandeja Clientes** del operador.
- [ ] Operador atiende → ve mapa en paso **Visita**.
- [ ] Operador elige prioridad **Alta**, sale con **Guardar borrador** → al reabrir sigue **Alta**.
- [ ] Operador marca **No pude reunirme** → estado `cerrada_sin_visita`, no editable.
- [ ] Cliente crea nueva solicitud → nuevo expediente en bandeja.
- [ ] Operador marca **Sí, me reuní** → puede continuar a crédito y comité.
- [ ] Comité web muestra mapa y prioridad en revisión.

---

## 7. Contacto técnico entre repos

| Repo | Rol |
|------|-----|
| **app clientes** (ruta a definir por Jorge) | Alta de solicitud + GPS + re-solicitud |
| **appbanco_cmachuancayo_ventas** | Operador, comité web, migraciones SQL |
| **Supabase** `appbanco-cmachuancayo` | Fuente única de verdad |

Variables de entorno Supabase (URL + anon key) deben ser las **mismas** en ambas apps si comparten proyecto.

---

## 8. Ejemplo Supabase (Dart — app clientes)

```dart
await supabase.from('solicitudes_credito').insert({
  'numero_expediente': 'EXP-CLIENTE-${DateTime.now().millisecondsSinceEpoch}',
  'asesor_id': null,
  'agencia_id': 1,
  'cliente_id': clienteId,
  'monto_solicitado': monto,
  'plazo_meses': plazo,
  'moneda': 'PEN',
  'tipo_cuota': 'mensual',
  'garantia': 'sin_garantia',
  'destino_credito': destino,
  'estado': 'solicitada_cliente',
  'direccion_visita': direccion,
  'latitud': position.latitude,
  'longitud': position.longitude,
  'prioridad_etiqueta': 'normal',
});
```

---

*Última actualización: alineado con migración `05_prioridad_ubicacion_visita.sql` y wizard de solicitud en app ventas.*
