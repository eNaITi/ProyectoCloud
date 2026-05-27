import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_widgets.dart';

class ReservaScreen extends StatefulWidget {
  final Doctor doctor;
  const ReservaScreen({super.key, required this.doctor});

  @override
  State<ReservaScreen> createState() => _ReservaScreenState();
}

class _ReservaScreenState extends State<ReservaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _razonController = TextEditingController();
  final _notasController = TextEditingController();

  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaSeleccionada;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _razonController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  // Abre el selector de fecha
  Future<void> _seleccionarFecha() async {
    final hoy = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: hoy.add(const Duration(days: 1)),
      firstDate: hoy.add(const Duration(days: 1)), // mínimo mañana
      lastDate: hoy.add(const Duration(days: 90)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.medicalBlue,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _fechaSeleccionada = picked);
  }

  // Abre el selector de hora
  Future<void> _seleccionarHora() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.medicalBlue,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _horaSeleccionada = picked);
  }

  // Combina fecha y hora en formato ISO para Django
  String _buildFechaHoraISO() {
    final f = _fechaSeleccionada!;
    final h = _horaSeleccionada!;
    final dt = DateTime(f.year, f.month, f.day, h.hour, h.minute);
    return dt.toIso8601String(); // "2024-12-25T10:30:00.000"
  }

  String _formatFecha() {
    if (_fechaSeleccionada == null) return 'Seleccionar fecha';
    final f = _fechaSeleccionada!;
    return '${f.day.toString().padLeft(2, '0')}/${f.month.toString().padLeft(2, '0')}/${f.year}';
  }

  String _formatHora() {
    if (_horaSeleccionada == null) return 'Seleccionar hora';
    final h = _horaSeleccionada!;
    final ampm = h.hour >= 12 ? 'PM' : 'AM';
    final hora = h.hour > 12 ? h.hour - 12 : (h.hour == 0 ? 12 : h.hour);
    return '${hora.toString().padLeft(2, '0')}:${h.minute.toString().padLeft(2, '0')} $ampm';
  }

  Future<void> _confirmarReserva() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fechaSeleccionada == null) {
      setState(() => _errorMessage = 'Por favor selecciona una fecha.');
      return;
    }
    if (_horaSeleccionada == null) {
      setState(() => _errorMessage = 'Por favor selecciona una hora.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ApiService.crearReserva(
        doctorId: int.parse(widget.doctor.id),
        fechaHora: _buildFechaHoraISO(),
        razonConsulta: _razonController.text.trim(),
        notas: _notasController.text.trim(),
      );

      if (!mounted) return;
      // Mostrar confirmación y volver
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: Color(0xFF16A34A), size: 36),
              ),
              const SizedBox(height: 16),
              const Text('¡Reserva Confirmada!',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 8),
              Text(
                'Tu cita con ${widget.doctor.name} fue agendada para el ${_formatFecha()} a las ${_formatHora()}.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 20),
              GradientButton(
                text: 'Aceptar',
                onPressed: () {
                  Navigator.of(context).pop(); // cierra el dialog
                  Navigator.of(context).pop(); // vuelve al listado
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error al crear la reserva. Intenta nuevamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.medicalGray,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.medicalBlue,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: GradientHeader(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Reservar Cita',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          )),
                      const SizedBox(height: 4),
                      Text(
                        'con ${widget.doctor.name}',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Info del doctor
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8)
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.medicalBlue, AppColors.medicalTeal],
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(widget.doctor.avatarInitials,
                                  style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.doctor.name,
                                    style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.medicalDark)),
                                Text(widget.doctor.specialty,
                                    style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13,
                                        color: AppColors.medicalTeal)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Error message
                    if (_errorMessage != null) ...[
                      AlertMessage(message: _errorMessage!, isError: true),
                      const SizedBox(height: 16),
                    ],

                    // Selector de fecha y hora
                    const _SectionTitle(text: 'Fecha y Hora'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _SelectorButton(
                            icon: Icons.calendar_today_outlined,
                            label: _formatFecha(),
                            isSelected: _fechaSeleccionada != null,
                            onTap: _seleccionarFecha,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SelectorButton(
                            icon: Icons.access_time_outlined,
                            label: _formatHora(),
                            isSelected: _horaSeleccionada != null,
                            onTap: _seleccionarHora,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Razón de consulta
                    const _SectionTitle(text: 'Razón de Consulta'),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _razonController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Describe brevemente el motivo de tu consulta...',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: AppColors.medicalBlue, width: 2),
                        ),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Por favor ingresa la razón de consulta'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Notas adicionales (opcional)
                    const _SectionTitle(text: 'Notas Adicionales (opcional)'),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _notasController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Alergias, medicamentos actuales, etc...',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: AppColors.medicalBlue, width: 2),
                        ),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Botón confirmar
                    GradientButton(
                      text: 'Confirmar Reserva',
                      onPressed: _confirmarReserva,
                      isLoading: _isLoading,
                      icon: Icons.check_circle_outline_rounded,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Widgets auxiliares
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.medicalDark,
        ));
  }
}

class _SelectorButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectorButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.medicalBlue : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05), blurRadius: 8)
          ],
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 18,
                color: isSelected
                    ? AppColors.medicalBlue
                    : const Color(0xFF9CA3AF)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected
                      ? AppColors.medicalDark
                      : const Color(0xFF9CA3AF),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}