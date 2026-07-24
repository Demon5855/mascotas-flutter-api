import 'package:flutter/material.dart';
import '../models/mascota.dart';
import '../services/mascota_service.dart';
import 'mascota_form.dart';

class MascotaListPage extends StatefulWidget {
  const MascotaListPage({super.key});

  @override
  State<MascotaListPage> createState() => _MascotaListPageState();
}

class _MascotaListPageState extends State<MascotaListPage> {
  List<Mascota> _allMascotas = [];
  List<Mascota> _filteredMascotas = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  String _getMascotaEmoji(String especie) {
    final e = especie.toLowerCase();
    if (e.contains('perro') || e.contains('dog')) return '🐶';
    if (e.contains('gato') || e.contains('cat')) return '🐱';
    if (e.contains('ave') || e.contains('pájaro') || e.contains('bird')) return '🐦';
    if (e.contains('pez') || e.contains('fish')) return '🐠';
    if (e.contains('conejo') || e.contains('rabbit')) return '🐰';
    if (e.contains('tortuga') || e.contains('turtle')) return '🐢';
    if (e.contains('hámster') || e.contains('hamster')) return '🐹';
    return '🐾';
  }

  LinearGradient _getGradientForMascota(String name) {
    final int hash = name.codeUnits.fold(0, (prev, elem) => prev + elem);
    final List<List<Color>> gradients = [
      [const Color(0xFF4FACFE), const Color(0xFF00F2FE)],
      [const Color(0xFF43E97B), const Color(0xFF38F9D7)],
      [const Color(0xFFFA709A), const Color(0xFFFEE140)],
      [const Color(0xFF30CFD0), const Color(0xFF330867)],
      [const Color(0xFFF6D365), const Color(0xFFFDA085)],
    ];
    final selected = gradients[hash % gradients.length];
    return LinearGradient(colors: selected, begin: Alignment.topLeft, end: Alignment.bottomRight);
  }

  @override
  void initState() {
    super.initState();
    _loadMascotas();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMascotas() async {
    setState(() => _isLoading = true);
    try {
      final mascotas = await MascotaService.getMascotas();
      if (mounted) {
        setState(() {
          _allMascotas = mascotas;
          _applyFiltersAndSearch();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar mascotas: $e')),
        );
      }
    }
  }

  void _applyFiltersAndSearch() {
    List<Mascota> temp = List.from(_allMascotas);
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      temp = temp.where((m) {
        final nombre = m.nombre.toLowerCase();
        final especie = m.especie.toLowerCase();
        final raza = (m.raza ?? '').toLowerCase();
        return nombre.contains(query) || especie.contains(query) || raza.contains(query);
      }).toList();
    }
    setState(() {
      _filteredMascotas = temp;
    });
  }

  Future<void> _confirmDelete(Mascota mascota) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.delete_outline, color: Colors.red),
            ),
            const SizedBox(width: 12),
            const Text('Eliminar mascota'),
          ],
        ),
        content: Text('¿Despídete de "${mascota.nombre}"? Esta acción no se puede deshacer.',
            style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mascota.id != null) {
      try {
        await MascotaService.deleteMascota(mascota.id!);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            content: const Text('Mascota eliminada correctamente'),
            backgroundColor: theme.colorScheme.primary,
          ),
        );
        _loadMascotas();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mis Mascotas',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.primary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tienes ${_allMascotas.length} compañeros registrados',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.pets, color: theme.colorScheme.primary, size: 28),
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar a tu mascota...',
                    hintStyle: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                    prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                                _applyFiltersAndSearch();
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                      _applyFiltersAndSearch();
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: theme.colorScheme.primary))
                  : _filteredMascotas.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: _loadMascotas,
                          color: theme.colorScheme.primary,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                            itemCount: _filteredMascotas.length,
                            physics: const BouncingScrollPhysics(),
                            itemBuilder: (context, index) {
                              final mascota = _filteredMascotas[index];
                              final emoji = _getMascotaEmoji(mascota.especie);
                              final gradient = _getGradientForMascota(mascota.nombre);
                              
                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 24,
                                      offset: const Offset(0, 8),
                                    )
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(24),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(24),
                                    onTap: () async {
                                      final updated = await Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => MascotaForm(mascota: mascota)),
                                      );
                                      if (updated == true) _loadMascotas();
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Row(
                                        children: [
                                          Hero(
                                            tag: 'avatar_${mascota.id}',
                                            child: Container(
                                              width: 64,
                                              height: 64,
                                              decoration: BoxDecoration(
                                                gradient: gradient,
                                                borderRadius: BorderRadius.circular(18),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: gradient.colors.last.withValues(alpha: 0.3),
                                                    blurRadius: 12,
                                                    offset: const Offset(0, 4),
                                                  )
                                                ],
                                              ),
                                              child: Center(
                                                child: Text(
                                                  emoji,
                                                  style: const TextStyle(fontSize: 32),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  mascota.nombre,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 18,
                                                    letterSpacing: -0.5,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${mascota.especie}${mascota.raza != null && mascota.raza!.isNotEmpty ? ' • ${mascota.raza}' : ''}',
                                                  style: TextStyle(
                                                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                if (mascota.edad != null || mascota.peso != null) ...[
                                                  const SizedBox(height: 8),
                                                  Row(
                                                    children: [
                                                      if (mascota.edad != null)
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                          decoration: BoxDecoration(
                                                            color: theme.colorScheme.surfaceContainerHighest,
                                                            borderRadius: BorderRadius.circular(8),
                                                          ),
                                                          child: Text(
                                                            '${mascota.edad} años',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight: FontWeight.bold,
                                                              color: theme.colorScheme.primary,
                                                            ),
                                                          ),
                                                        ),
                                                      if (mascota.edad != null && mascota.peso != null)
                                                        const SizedBox(width: 8),
                                                      if (mascota.peso != null)
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                          decoration: BoxDecoration(
                                                            color: theme.colorScheme.surfaceContainerHighest,
                                                            borderRadius: BorderRadius.circular(8),
                                                          ),
                                                          child: Text(
                                                            '${mascota.peso} kg',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight: FontWeight.bold,
                                                              color: theme.colorScheme.primary,
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                            onPressed: () => _confirmDelete(mascota),
                                            style: IconButton.styleFrom(
                                              backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MascotaForm()),
          );
          if (created == true) {
            _loadMascotas();
          }
        },
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    final isSearchActive = _searchQuery.isNotEmpty;
    
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [theme.colorScheme.primary.withValues(alpha: 0.2), theme.colorScheme.secondary.withValues(alpha: 0.1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  isSearchActive ? '🔍' : '🐶',
                  style: const TextStyle(fontSize: 64),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                isSearchActive ? 'No hay resultados' : '¡Dale la bienvenida!',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              Text(
                isSearchActive
                    ? 'No encontramos mascotas con ese nombre.'
                    : 'Aún no has registrado a tus mejores amigos. Toca el botón "+" para comenzar.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  height: 1.5,
                ),
              ),
              if (isSearchActive) ...[
                const SizedBox(height: 24),
                TextButton.icon(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _applyFiltersAndSearch();
                    });
                  },
                  icon: const Icon(Icons.clear),
                  label: const Text('Limpiar búsqueda', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
