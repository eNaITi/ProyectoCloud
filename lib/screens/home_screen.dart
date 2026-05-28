import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/doctor.dart';
import '../widgets/doctor_card.dart';
import '../widgets/gradient_widgets.dart';
import '../services/api_service.dart';
import 'doctor_detail_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _selectedSpecialty = 'Todas';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Doctores
  List<Doctor> _doctors = [];
  bool _isLoadingDoctors = true;

  // Perfil del usuario logueado
  String _nombreUsuario = '';
  String _emailUsuario = '';
  String _telefonoUsuario = '';
  String _inicialesUsuario = '';
  bool _isLoadingPerfil = true;

  List<dynamic> _reservas = [];
  bool _isLoadingReservas = true;

  List<Doctor> get _filteredDoctors {
    return _doctors.where((d) {
      final matchesSpecialty =
          _selectedSpecialty == 'Todas' || d.specialty == _selectedSpecialty;
      final matchesSearch = _searchQuery.isEmpty ||
          d.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          d.specialty.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesSpecialty && matchesSearch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadDoctors();
    _loadPerfil();
    _loadReservas();
  }

  Future<void> _loadDoctors() async {
    try {
      final data = await ApiService.getDoctors();
      setState(() {
        _doctors = data
            .map((json) => Doctor(
                  id: json['id'].toString(),
                  name: json['nombre'],
                  specialty: json['especialidad_display'],
                  hospital: json['email'] ?? '',
                  rating: 0.0, // no viene en la API
                  reviews: 0, // no viene en la API
                  availability: '', // no viene en la API
                  isAvailable:
                      json['disponible'] ?? false, // era 'is_available'
                  avatarInitials: (json['nombre'] as String)
                      .split(' ')
                      .where((s) => s.isNotEmpty)
                      .take(2)
                      .map((s) => s[0].toUpperCase())
                      .join(), // genera iniciales del nombre
                  experience:
                      '${json['experiencia_anos']} años', // era 'experience'
                ))
            .toList();
        _isLoadingDoctors = false;
      });
    } catch (e) {
      setState(() => _isLoadingDoctors = false);
    }
  }

  Future<void> _loadPerfil() async {
    try {
      final perfil = await ApiService.obtenerMiPerfil();

      final nombreCompleto = perfil['nombre_completo'] ?? 'Usuario';
      final email = perfil['usuario']['email'] ?? '';
      final telefono = perfil['telefono'] ?? '';
      final partes = (nombreCompleto as String)
          .trim()
          .split(' ')
          .where((s) => s.isNotEmpty)
          .toList();
      final iniciales = partes.take(2).map((s) => s[0].toUpperCase()).join();

      setState(() {
        _nombreUsuario = nombreCompleto;
        _emailUsuario = email;
        _telefonoUsuario = telefono;
        _inicialesUsuario = iniciales.isNotEmpty ? iniciales : 'U';
        _isLoadingPerfil = false;
      });
    } catch (e) {
      setState(() {
        _nombreUsuario = 'Usuario';
        _inicialesUsuario = 'U';
        _isLoadingPerfil = false;
      });
    }
  }

  Future<void> _loadReservas() async {
    try {
      final data = await ApiService.getReservas();
      setState(() {
        _reservas = data;
        _isLoadingReservas = false;
      });
    } catch (e) {
      setState(() => _isLoadingReservas = false);
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.medicalGray,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeTab(),
          _buildAppointmentsTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 12,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (i) => setState(() => _selectedIndex = i),
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.medicalBlue,
          unselectedItemColor: const Color(0xFF9CA3AF),
          selectedLabelStyle: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
          unselectedLabelStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
          ),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today_rounded),
              label: 'Citas',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab() {
    if (_isLoadingDoctors) {
      return const Center(child: CircularProgressIndicator());
    }
    return CustomScrollView(
      slivers: [
        // App bar con gradiente
        SliverAppBar(
          expandedHeight: 190,
          pinned: true,
          backgroundColor: AppColors.medicalBlue,
          actions: [
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.notifications_outlined,
                    color: Colors.white, size: 20),
              ),
              onPressed: () {},
            ),
            const SizedBox(width: 8),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: GradientHeader(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.favorite,
                              color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Medical Reserva',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Saludo con nombre real del usuario
                    Text(
                      _isLoadingPerfil
                          ? 'Bienvenido 👋'
                          : 'Hola, $_nombreUsuario 👋',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Encuentra al especialista que necesitas',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8),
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Buscador
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Buscar doctor o especialidad...',
                    prefixIcon: const Icon(Icons.search,
                        color: AppColors.medicalBlue, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close,
                                size: 18, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: AppColors.medicalBlue, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 20),

                // Stats rápidas
                Row(
                  children: [
                    _statCard('${_doctors.length}', 'Especialistas',
                        Icons.people_outline),
                    const SizedBox(width: 12),
                    _statCard('24/7', 'Disponible', Icons.access_time_outlined),
                    const SizedBox(width: 12),
                    _statCard('4.8★', 'Valoración', Icons.star_outline),
                  ],
                ),
                const SizedBox(height: 20),

                // Filtros de especialidad
                const Text(
                  'Especialidades',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.medicalDark,
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),

        // Chips de filtro
        SliverToBoxAdapter(
          child: SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: specialties.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final s = specialties[i];
                final isSelected = s == _selectedSpecialty;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSpecialty = s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [
                                AppColors.medicalBlue,
                                AppColors.medicalTeal
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            )
                          : null,
                      color: isSelected ? null : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      s,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        color:
                            isSelected ? Colors.white : const Color(0xFF6B7280),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Row(
              children: [
                const Text(
                  'Doctores',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.medicalDark,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.medicalLightBlue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_filteredDoctors.length}',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.medicalBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Grid de doctores
        _filteredDoctors.isEmpty
            ? SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 48, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text(
                        'No se encontraron resultados',
                        style: TextStyle(
                            fontFamily: 'Inter', color: Colors.grey[400]),
                      ),
                    ],
                  ),
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.58,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => DoctorCard(
                      doctor: _filteredDoctors[i],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DoctorDetailScreen(doctor: _filteredDoctors[i]),
                        ),
                      ),
                    ),
                    childCount: _filteredDoctors.length,
                  ),
                ),
              ),
      ],
    );
  }

  Widget _statCard(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppColors.medicalTeal),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.medicalBlue,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 10,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentsTab() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: AppColors.medicalBlue,
          title: const Text('Mis Citas',
              style: TextStyle(
                  fontFamily: 'Inter',
                  color: Colors.white,
                  fontWeight: FontWeight.w700)),
          flexibleSpace: const FlexibleSpaceBar(
            background: GradientHeader(child: SizedBox()),
          ),
        ),
        if (_isLoadingReservas)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_reservas.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 12)
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: AppColors.medicalLightBlue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.calendar_today_outlined,
                              size: 32, color: AppColors.medicalBlue),
                        ),
                        const SizedBox(height: 16),
                        const Text('Sin citas agendadas',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.medicalDark,
                            )),
                        const SizedBox(height: 8),
                        const Text(
                          'Reserva una cita con alguno de nuestros especialistas',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              color: Color(0xFF9CA3AF)),
                        ),
                        const SizedBox(height: 24),
                        GradientButton(
                          text: 'Buscar Doctor',
                          onPressed: () => setState(() => _selectedIndex = 0),
                          icon: Icons.search,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final r = _reservas[i];
                  final estado = r['estado'] ?? 'pendiente';
                  final Color estadoColor = estado == 'confirmada'
                      ? const Color(0xFF16A34A)
                      : estado == 'cancelada'
                          ? const Color(0xFFEF4444)
                          : estado == 'completada'
                              ? AppColors.medicalBlue
                              : const Color(0xFFD97706);
                  final Color estadoBg = estado == 'confirmada'
                      ? const Color(0xFFDCFCE7)
                      : estado == 'cancelada'
                          ? const Color(0xFFFEE2E2)
                          : estado == 'completada'
                              ? AppColors.medicalLightBlue
                              : const Color(0xFFFEF3C7);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [
                                  AppColors.medicalBlue,
                                  AppColors.medicalTeal
                                ]),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.person_outline,
                                  color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r['doctor_nombre'] ?? 'Doctor',
                                      style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.medicalDark)),
                                  Text(r['especialidad'] ?? '',
                                      style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12,
                                          color: AppColors.medicalTeal)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: estadoBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                r['estado_display'] ?? estado,
                                style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: estadoColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: Color(0xFFF3F4F6)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                size: 14, color: Color(0xFF9CA3AF)),
                            const SizedBox(width: 6),
                            Text(r['fecha_hora'] ?? '',
                                style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    color: Color(0xFF6B7280))),
                          ],
                        ),
                        if ((r['razon_consulta'] ?? '').isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.notes_outlined,
                                  size: 14, color: Color(0xFF9CA3AF)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(r['razon_consulta'],
                                    style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12,
                                        color: Color(0xFF6B7280)),
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
                childCount: _reservas.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProfileTab() {
    if (_isLoadingPerfil) {
      return const Center(child: CircularProgressIndicator());
    }
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 180,
          pinned: true,
          backgroundColor: AppColors.medicalBlue,
          flexibleSpace: FlexibleSpaceBar(
            background: GradientHeader(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Avatar con iniciales reales del usuario
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.4), width: 2),
                      ),
                      child: Center(
                        child: Text(_inicialesUsuario,
                            style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Nombre real del usuario
                    Text(_nombreUsuario,
                        style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    const Text('Paciente',
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _profileSection('Información Personal', [
                  _profileItem(
                      Icons.person_outline, 'Nombre completo', _nombreUsuario),
                  _profileItem(Icons.email_outlined, 'Correo', _emailUsuario),
                  _profileItem(
                      Icons.phone_outlined, 'Teléfono', _telefonoUsuario),
                ]),
                const SizedBox(height: 16),
                _profileSection('Configuración', [
                  _profileItem(Icons.notifications_outlined, 'Notificaciones',
                      'Activadas'),
                  _profileItem(Icons.language_outlined, 'Idioma', 'Español'),
                  _profileItem(
                      Icons.security_outlined, 'Privacidad', 'Ver ajustes'),
                ]),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _logout,
                  child: Container(
                    width: double.infinity,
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
                    child: const Row(
                      children: [
                        Icon(Icons.logout_rounded,
                            color: Color(0xFFEF4444), size: 20),
                        SizedBox(width: 12),
                        Text('Cerrar Sesión',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFEF4444),
                            )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _profileSection(String title, List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(title,
                style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280))),
          ),
          ...items,
        ],
      ),
    );
  }

  Widget _profileItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.medicalLightBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.medicalBlue, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: Color(0xFF9CA3AF))),
                Text(
                  value.isNotEmpty ? value : '—',
                  style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.medicalDark),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFFD1D5DB), size: 18),
        ],
      ),
    );
  }
}
