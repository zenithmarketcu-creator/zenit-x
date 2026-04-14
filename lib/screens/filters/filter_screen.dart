import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../home/home_screen.dart' show kCategories, kLocations;

class FilterScreen extends StatefulWidget {
  final String currentCategory;
  final String currentLocation;
  final double? currentMaxPrice;

  const FilterScreen({
    super.key,
    required this.currentCategory,
    required this.currentLocation,
    this.currentMaxPrice,
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late String _category;
  late String _location;
  late double _maxPrice;
  String _condition = 'Todos';
  bool _onlyWithDelivery = false;

  @override
  void initState() {
    super.initState();
    _category = widget.currentCategory;
    _location = widget.currentLocation;
    _maxPrice = widget.currentMaxPrice ?? 200000;
  }

  void _apply() {
    Navigator.pop(context, {
      'category': _category,
      'location': _location,
      'maxPrice': _maxPrice < 200000 ? _maxPrice : null,
    });
  }

  void _reset() {
    setState(() {
      _category = 'Todos';
      _location = 'Todo Cuba';
      _maxPrice = 200000;
      _condition = 'Todos';
      _onlyWithDelivery = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenitColors.background,
      appBar: AppBar(
        title: const Text('Filtros'),
        actions: [
          TextButton(
            onPressed: _reset,
            child: const Text('Limpiar', style: TextStyle(color: Colors.white70)),
          ),
          const SizedBox(width: 4),
        ],
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Ubicación
          _sectionTitle('Ubicación'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kLocations.map((loc) => _FilterChip(
              label: loc,
              selected: _location == loc,
              onTap: () => setState(() => _location = loc),
            )).toList(),
          ),
          const SizedBox(height: 24),
          // Precio
          _sectionTitle('Precio máximo'),
          Row(
            children: [
              const Text('0', style: TextStyle(color: ZenitColors.textSecondary)),
              Expanded(
                child: Slider(
                  value: _maxPrice,
                  min: 0,
                  max: 200000,
                  divisions: 40,
                  activeColor: ZenitColors.primary,
                  onChanged: (v) => setState(() => _maxPrice = v),
                ),
              ),
              Text(
                _maxPrice >= 200000 ? 'Sin límite' : '${_maxPrice.toInt()} CUP',
                style: const TextStyle(color: ZenitColors.primary, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Estado
          _sectionTitle('Estado del producto'),
          Wrap(
            spacing: 8,
            children: ['Todos', 'Nuevo', 'Usado', 'Reservado'].map((s) => _FilterChip(
              label: s,
              selected: _condition == s,
              onTap: () => setState(() => _condition = s),
            )).toList(),
          ),
          const SizedBox(height: 24),
          // Categoría
          _sectionTitle('Categoría'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kCategories.map((cat) => _FilterChip(
              label: cat,
              selected: _category == cat,
              onTap: () => setState(() => _category = cat),
            )).toList(),
          ),
          const SizedBox(height: 24),
          // Entrega
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: ZenitColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ZenitColors.border),
            ),
            child: Row(
              children: [
                const Text('Método de entrega', style: TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                Switch(
                  value: _onlyWithDelivery,
                  activeColor: ZenitColors.primary,
                  onChanged: (v) => setState(() => _onlyWithDelivery = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        color: ZenitColors.surface,
        child: ElevatedButton(
          onPressed: _apply,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          child: const Text('Mostrar resultados', style: TextStyle(fontSize: 16)),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? ZenitColors.primary : ZenitColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? ZenitColors.primary : ZenitColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : ZenitColors.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
