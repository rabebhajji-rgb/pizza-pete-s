import 'package:flutter/material.dart';

class OrderScreen extends StatefulWidget {
  // Appelée quand l'utilisateur confirme (la pizza est ajoutée au panier)
  final void Function(Map<String, dynamic> pizza) onOrder;

  // Optionnel : pré-remplissage (Surprise Me, Re-order my fave)
  final Map<String, dynamic>? prefill;

  const OrderScreen({super.key, required this.onOrder, this.prefill});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  static const Color _red = Color(0xFFC62828);

  static const Map<String, Map<String, dynamic>> _recipes = {
    'Neptune (Thon)': {
      'baseExtra': 3.0,
      'image':
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=700&q=80',
    },
    '4 Saisons': {
      'baseExtra': 5.0,
      'image':
          'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=700&q=80',
    },
    'Margherita': {
      'baseExtra': 0.0,
      'image':
          'https://images.unsplash.com/photo-1604068549290-dea0e4a305ca?auto=format&fit=crop&w=700&q=80',
    },
    'Pepperoni': {
      'baseExtra': 4.0,
      'image':
          'https://images.unsplash.com/photo-1628840042765-356cda07504e?auto=format&fit=crop&w=700&q=80',
    },
    'Poulet BBQ': {
      'baseExtra': 4.0,
      'image':
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=700&q=80',
    },
    'Végétarienne': {
      'baseExtra': 3.0,
      'image':
          'https://images.unsplash.com/photo-1593560708920-61dd98c46a4e?auto=format&fit=crop&w=700&q=80',
    },
  };

  static const Map<String, double> _sizes = {
    'Petit': 12,
    'Moyen': 16,
    'Grand': 20,
  };

  static const List<String> _crusts = [
    'Classique',
    'Fine',
    'Fourrée au fromage',
  ];

  static const Map<String, double> _methods = {
    'Livraison': 3,
    'À emporter': 0,
  };

  static const Map<String, double> _extras = {
    'Thon': 2,
    'Pepperoni': 2,
    'Poulet': 2,
    'Jambon / Dinde': 2,
    'Champignons': 2,
    'Oignons': 2,
    'Olives noires': 2,
    'Poivrons': 2,
    'Fromage supplémentaire': 2,
    'Eau 0,5 L': 1,
    'Eau 1 L': 2,
    'Canette': 2.5,
  };

  String _pizzaType = 'Neptune (Thon)';
  String _size = 'Moyen';
  String _crust = 'Classique';
  String _method = 'Livraison';
  int _qty = 1;
  bool _isFavorite = false;
  final Set<String> _selectedExtras = {};
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _applyPrefill();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _applyPrefill() {
    final p = widget.prefill;
    if (p == null) return;

    final type = p['pizzaType'] as String?;
    if (type != null && _recipes.containsKey(type)) _pizzaType = type;

    const sizeMap = {'Small': 'Petit', 'Medium': 'Moyen', 'Large': 'Grand'};
    final size = p['size'] as String?;
    if (size != null) {
      final mapped = sizeMap[size] ?? size;
      if (_sizes.containsKey(mapped)) _size = mapped;
    }

    final crust = p['crust'] as String?;
    if (crust != null && _crusts.contains(crust)) _crust = crust;

    const methodMap = {
      'Delivery': 'Livraison',
      'CarryOut': 'À emporter',
      'Pickup': 'À emporter',
    };
    final method = p['method'] as String?;
    if (method != null) {
      final mapped = methodMap[method] ?? method;
      if (_methods.containsKey(mapped)) _method = mapped;
    }

    final phone = p['phone'] as String?;
    if (phone != null) _phoneController.text = phone;
    final comment = p['comment'] as String?;
    if (comment != null) _commentController.text = comment;
    if (p['editing'] == true) _isFavorite = p['isFavorite'] == true;

    final qty = p['qty'];
    if (qty is int && qty > 0) _qty = qty;

    final toppings = p['toppings'];
    if (toppings is List) {
      for (final t in toppings) {
        final raw = t.toString();
        final name = raw == 'Extra Fromage' ? 'Fromage supplémentaire' : raw;
        if (_extras.containsKey(name)) _selectedExtras.add(name);
      }
    }
  }

  double get _deliveryFee => _methods[_method] ?? 0;

  double get _unitPrice {
    final base = _sizes[_size] ?? 0;
    final pizzaExtra = (_recipes[_pizzaType]!['baseExtra'] as double);
    double extras = 0;
    for (final e in _selectedExtras) {
      extras += _extras[e] ?? 0;
    }
    return base + pizzaExtra + extras;
  }

  double get _total => _unitPrice * _qty + _deliveryFee;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  void _confirm() {
    final recipe = _recipes[_pizzaType]!;
    final extras = _selectedExtras.toList();
    final phone = _phoneController.text.replaceAll(' ', '');

    // Le numéro est obligatoire pour la livraison
    if (_method == 'Livraison' && !RegExp(r'^[234579]\d{7}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Entre un numéro de téléphone valide (8 chiffres).'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final details = <String>[
      'Pâte $_crust',
      _method == 'Livraison'
          ? 'Livraison (+${_fmt(_deliveryFee)} DT)'
          : 'À emporter',
      if (_method == 'Livraison') 'Tél : +216 $phone',
      if (extras.isNotEmpty) extras.join(', '),
      if (_commentController.text.trim().isNotEmpty)
        'Note : ${_commentController.text.trim()}',
    ];

    const sizeApi = {'Petit': 'Small', 'Moyen': 'Medium', 'Grand': 'Large'};
    const methodApi = {'Livraison': 'Delivery', 'À emporter': 'CarryOut'};

    final pizza = <String, dynamic>{
      'id': 'order-${DateTime.now().millisecondsSinceEpoch}',
      'name': '$_pizzaType ($_size)${_qty > 1 ? ' ×$_qty' : ''}',
      'category': 'Personnalisée',
      'description': details.join(' • '),
      'price': _total,
      'rating': 5.0,
      'image': recipe['image'],
      // Données structurées envoyées au backend (POST /api/orders)
      'order': {
        'pizzaType': _pizzaType,
        'method': methodApi[_method],
        'size': sizeApi[_size],
        'crust': _crust,
        'qty': _qty,
        'toppings': extras,
        'totalPrice': _total,
        'isFavorite': _isFavorite,
        'phone': _method == 'Livraison' ? phone : null,
        'comment': _commentController.text.trim(),
      },
    };

    widget.onOrder(pizza);
    Navigator.pop(context);
  }

  // Cartes avec photo, comme sur le web
  static const Map<String, List<String>> _details = {
    'Neptune (Thon)': ['⭐ Best-seller', 'Sauce tomate, mozzarella, thon entier, oignons frais et olives noires.'],
    '4 Saisons': ['🍀 Généreuse', 'Champignons frais, poivrons croquants, olives noires et jambon de dinde.'],
    'Margherita': ['🧀 Classique', 'La classique : sauce tomate maison, double mozzarella fondante et origan.'],
    'Pepperoni': ['🔥 Épicée', 'Tranches de pepperoni grillées, mozzarella filante et sauce tomate épicée.'],
    'Poulet BBQ': ['🍗 Gourmande', 'Émincé de poulet mariné, oignons caramélisés, poivrons et touche fumée.'],
    'Végétarienne': ['🥗 Fraîcheur', 'Un mélange coloré de légumes frais du marché sur une base mozzarella.'],
  };

  Widget _recipeCard(String name) {
    final selected = _pizzaType == name;
    final recipe = _recipes[name]!;
    final price = (_sizes[_size] ?? 0) + (recipe['baseExtra'] as double);

    return GestureDetector(
      onTap: () => setState(() {
        _pizzaType = name;
        _selectedExtras.clear();
      }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF0F0) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? _red : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.network(
                  recipe['image'] as String,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 140,
                    child: Center(child: Text('🍕', style: TextStyle(fontSize: 40))),
                  ),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(_details[name]![0],
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                ),
                if (selected)
                  const Positioned(
                    right: 10,
                    top: 10,
                    child: CircleAvatar(
                      radius: 13,
                      backgroundColor: _red,
                      child: Icon(Icons.check, size: 16, color: Colors.white),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(_details[name]![1],
                      style: TextStyle(fontSize: 12.5, color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Text('${_fmt(price)} DT  ($_size)',
                      style: const TextStyle(color: _red, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text('Commander'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2D2D2D),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _section(
                  '1. Choisis ta Pizza',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: _recipes.keys.map(_recipeCard).toList(),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Text(
                            'Quantité :',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: _qty > 1
                                ? () => setState(() => _qty--)
                                : null,
                          ),
                          Text(
                            '$_qty',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            color: _red,
                            onPressed: _qty < 20
                                ? () => setState(() => _qty++)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                _section(
                  '2. Taille, Pâte & Mode de réception',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Taille de la pizza :'),
                      Row(
                        children: _sizes.entries.map((e) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _tile(
                                title: e.key,
                                subtitle: 'Base ${_fmt(e.value)} DT',
                                selected: _size == e.key,
                                onTap: () => setState(() => _size = e.key),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      _label('Type de pâte :'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _crusts
                            .map((c) => _chip(
                                  label: c,
                                  selected: _crust == c,
                                  onTap: () => setState(() => _crust = c),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      _label('Mode de réception (pour toute la commande) :'),
                      Row(
                        children: _methods.entries.map((e) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _tile(
                                title: e.key == 'Livraison'
                                    ? '🛵 Livraison'
                                    : '🛍️ À emporter',
                                subtitle: e.value == 0
                                    ? 'Gratuit (0 DT)'
                                    : '+${_fmt(e.value)} DT frais',
                                selected: _method == e.key,
                                onTap: () => setState(() => _method = e.key),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      if (_method == 'Livraison') ...[
                        const SizedBox(height: 16),
                        _label('Numéro de téléphone (pour le livreur) :'),
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 8,
                          decoration: InputDecoration(
                            prefixText: '+216 ',
                            hintText: '8 chiffres',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                _section(
                  '3. Compléments alimentaires et boissons',
                  subtitle:
                      'Coche uniquement les suppléments ou boissons que vous souhaitez ajouter.',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _extras.entries.map((e) {
                      final selected = _selectedExtras.contains(e.key);
                      return FilterChip(
                        label: Text('${e.key}  +${_fmt(e.value)} DT'),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: const Color(0xFFFFE5E5),
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? _red : const Color(0xFF2D2D2D),
                        ),
                        side: BorderSide(
                          color: selected ? _red : Colors.grey.shade300,
                        ),
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedExtras.add(e.key);
                            } else {
                              _selectedExtras.remove(e.key);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),

                _section(
                  '4. Commentaire / Instructions spéciales 📝',
                  child: TextField(
                    controller: _commentController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText:
                          'Ex : Sans oignons, bien cuit, couper en 8 parts, sonner à l\'interphone...',
                      hintStyle:
                          TextStyle(color: Colors.grey[500], fontSize: 13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                _section(
                  '5. Pizza favorite ⭐',
                  // Material évite le warning "ListTile ink splashes"
                  child: Material(
                    color: Colors.transparent,
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Enregistrer comme ma pizza favorite'),
                      subtitle: const Text(
                        'Tu pourras la recommander avec "Re-order my fave".',
                      ),
                      value: _isFavorite,
                      onChanged: (v) => setState(() => _isFavorite = v),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Barre du bas : total + bouton
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${_fmt(_total)} DT',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: _red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _confirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        widget.prefill?['editing'] == true
                            ? 'Enregistrer la modification ✔'
                            : 'Ajouter au panier 🍕',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Petits widgets ----------

  Widget _section(String title, {String? subtitle, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _red,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12.5, color: Colors.grey[600]),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFE5E5) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? _red : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? _red : const Color(0xFF2D2D2D),
          ),
        ),
      ),
    );
  }

  Widget _tile({
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFE5E5) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? _red : Colors.grey.shade300,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected ? _red : const Color(0xFF2D2D2D),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                color: selected ? _red : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}