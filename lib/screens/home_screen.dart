import 'package:flutter/material.dart';
import '../data/sample_tires.dart';
import '../models/tire.dart';
import '../state/cart_controller.dart';
import '../widgets/tire_card.dart';
import 'cart_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.cart});

  final CartController cart;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedBrand = 'الكل';
  String? _width;
  String? _ratio;
  String? _rim;

  List<Tire> get _filteredTires {
    return sampleTires.where((t) {
      if (_selectedBrand != 'الكل' && t.brand != _selectedBrand) return false;
      if (_width != null && t.width != _width) return false;
      if (_ratio != null && t.ratio != _ratio) return false;
      if (_rim != null && t.rim != _rim) return false;
      return true;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _selectedBrand = 'الكل';
      _width = null;
      _ratio = null;
      _rim = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tires = _filteredTires;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.tire_repair, color: Color(0xFFF97316)),
            SizedBox(width: 8),
            Text(
              'إطاري برو',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: widget.cart,
            builder: (context, _) {
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => CartScreen(cart: widget.cart),
                    ),
                  );
                },
                icon: Badge.count(
                  count: widget.cart.totalQuantity,
                  isLabelVisible: widget.cart.totalQuantity > 0,
                  backgroundColor: const Color(0xFFF97316),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              );
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إطارات سيارات أصلية بأفضل الأسعار',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'توصيل عبر 58 ولاية • الدفع عند الاستلام',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _SizeDropdown(
                                label: 'العرض',
                                value: _width,
                                options: const ['185', '195', '205', '225', '235'],
                                onChanged: (v) => setState(() => _width = v),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SizeDropdown(
                                label: 'الارتفاع',
                                value: _ratio,
                                options: const ['45', '50', '55', '60', '65'],
                                onChanged: (v) => setState(() => _ratio = v),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SizeDropdown(
                                label: 'الجنط',
                                value: _rim,
                                options: const ['15', '16', '17', '18'],
                                prefix: 'R',
                                onChanged: (v) => setState(() => _rim = v),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _resetFilters,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('إعادة ضبط الفلاتر'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 54,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                scrollDirection: Axis.horizontal,
                itemCount: tireBrands.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final brand = tireBrands[index];
                  final selected = brand == _selectedBrand;
                  return ChoiceChip(
                    label: Text(brand),
                    selected: selected,
                    selectedColor: const Color(0xFF0F172A),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF0F172A),
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _selectedBrand = brand),
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            sliver: tires.isEmpty
                ? const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Text(
                          'لا توجد إطارات مطابقة لهذا البحث حالياً.',
                          style: TextStyle(color: Colors.grey, fontSize: 15),
                        ),
                      ),
                    ),
                  )
                : SliverList.separated(
                    itemCount: tires.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final tire = tires[index];
                      return TireCard(
                        tire: tire,
                        onAddToCart: () {
                          widget.cart.addTire(tire);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تمت إضافة ${tire.brand} ${tire.model} للسلة'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SizeDropdown extends StatelessWidget {
  const _SizeDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.prefix = '',
  });

  final String label;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      items: [
        const DropdownMenuItem<String>(value: null, child: Text('الكل')),
        ...options.map(
          (o) => DropdownMenuItem<String>(
            value: o,
            child: Text('$prefix$o'),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }
}
