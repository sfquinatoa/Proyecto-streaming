import 'package:material_ui/material_ui.dart';

/// Validaciones reutilizables para los formularios.
abstract final class Validar {
  static String? requerido(String? v, String campo) =>
      (v == null || v.trim().isEmpty) ? 'Ingresa tu $campo' : null;

  static String? correo(String? v) {
    if (v == null || v.trim().isEmpty) return 'Ingresa tu correo';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Correo no válido';
  }

  static String? contrasena(String? v) {
    if (v == null || v.isEmpty) return 'Ingresa tu contraseña';
    if (v.length < 6) return 'Mínimo 6 caracteres';
    return null;
  }
}

/// Campo de contraseña con botón para mostrar/ocultar (StatefulWidget).
class CampoContrasena extends StatefulWidget {
  final TextEditingController controller;
  final TextInputAction accion;
  final VoidCallback? onEnviar;

  const CampoContrasena({
    super.key,
    required this.controller,
    this.accion = TextInputAction.done,
    this.onEnviar,
  });

  @override
  State<CampoContrasena> createState() => _CampoContrasenaState();
}

class _CampoContrasenaState extends State<CampoContrasena> {
  bool _oculto = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _oculto,
      textInputAction: widget.accion,
      onFieldSubmitted: (_) => widget.onEnviar?.call(),
      validator: Validar.contrasena,
      decoration: InputDecoration(
        labelText: 'Contraseña',
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _oculto ? 'Mostrar' : 'Ocultar',
          icon: Icon(_oculto ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _oculto = !_oculto),
        ),
      ),
    );
  }
}

/// Contenedor común para las pantallas de login y registro.
class MarcoFormulario extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final Widget child;

  const MarcoFormulario({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(subtitulo, style: TextStyle(color: Colors.grey.shade400)),
                const SizedBox(height: 28),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
