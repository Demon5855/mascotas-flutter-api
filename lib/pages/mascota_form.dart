import 'package:flutter/material.dart';
import '../models/mascota.dart';
import '../services/mascota_service.dart';

class MascotaForm extends StatefulWidget {
  final Mascota? mascota;
  const MascotaForm({super.key, this.mascota});

  @override
  State<MascotaForm> createState() => _MascotaFormState();
}

class _MascotaFormState extends State<MascotaForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _especieController;
  late TextEditingController _razaController;
  late TextEditingController _edadController;
  late TextEditingController _pesoController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.mascota?.nombre ?? '');
    _especieController = TextEditingController(text: widget.mascota?.especie ?? '');
    _razaController = TextEditingController(text: widget.mascota?.raza ?? '');
    _edadController = TextEditingController(text: widget.mascota?.edad?.toString() ?? '');
    _pesoController = TextEditingController(text: widget.mascota?.peso?.toString() ?? '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _especieController.dispose();
    _razaController.dispose();
    _edadController.dispose();
    _pesoController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    final mascota = Mascota(
      id: widget.mascota?.id,
      nombre: _nombreController.text.trim(),
      especie: _especieController.text.trim(),
      raza: _razaController.text.trim().isEmpty ? null : _razaController.text.trim(),
      edad: int.tryParse(_edadController.text.trim()),
      peso: double.tryParse(_pesoController.text.trim()),
    );

    try {
      if (widget.mascota == null) {
        await MascotaService.createMascota(mascota);
      } else {
        await MascotaService.updateMascota(mascota);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.mascota == null ? 'Mascota registrada' : 'Datos actualizados'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  LinearGradient _getGradient() {
    return const LinearGradient(
      colors: [Color(0xFF009688), Color(0xFF4DB6AC)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.mascota != null;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? 'Editar Mascota' : 'Nueva Mascota',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Hero(
                          tag: isEditing ? 'avatar_${widget.mascota!.id}' : 'new_avatar',
                          child: Container(
                            width: 100,
                            height: 100,
                            margin: const EdgeInsets.only(bottom: 32),
                            decoration: BoxDecoration(
                              gradient: _getGradient(),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                )
                              ],
                            ),
                            child: const Center(
                              child: Text('🐾', style: TextStyle(fontSize: 48)),
                            ),
                          ),
                        ),
                      ),
                      
                      _buildTextField(
                        controller: _nombreController,
                        label: 'Nombre de la mascota',
                        icon: Icons.pets,
                        validator: (value) => value == null || value.trim().isEmpty ? 'Requerido' : null,
                      ),
                      const SizedBox(height: 20),
                      
                      _buildTextField(
                        controller: _especieController,
                        label: 'Especie (Perro, Gato...)',
                        icon: Icons.category_rounded,
                        validator: (value) => value == null || value.trim().isEmpty ? 'Requerido' : null,
                      ),
                      const SizedBox(height: 20),
                      
                      _buildTextField(
                        controller: _razaController,
                        label: 'Raza (Opcional)',
                        icon: Icons.fingerprint,
                      ),
                      const SizedBox(height: 20),
                      
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _edadController,
                              label: 'Edad (años)',
                              icon: Icons.cake,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: _buildTextField(
                              controller: _pesoController,
                              label: 'Peso (kg)',
                              icon: Icons.monitor_weight_outlined,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  )
                ],
              ),
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                      )
                    : Text(
                        isEditing ? 'Guardar Cambios' : 'Registrar Mascota',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
        ),
        prefixIcon: Icon(icon, color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
