import 'dart:math';
import 'package:flutter/material.dart';
import 'order_screen.dart';

class SurpriseScreen extends StatefulWidget {
  // Appelée quand l'utilisateur confirme la commande (pizza ajoutée au panier)
  final void Function(Map<String, dynamic> pizza) onOrder;

  const SurpriseScreen({super.key, required this.onOrder});

  @override
  State<SurpriseScreen> createState() => _SurpriseScreenState();
}

class _SurpriseScreenState extends State<SurpriseScreen>
    with SingleTickerProviderStateMixin {
  static const Map<String, Map<String, dynamic>> _recipes = {
    'Neptune (Thon)': {
      'baseExtra': 3,
      'description':
          'Sauce tomate, mozzarella, thon entier, oignons frais et olives noires.',
      'image':
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=700&q=80',
      'tag': '⭐ Best-seller',
    },
    '4 Saisons': {
      'baseExtra': 5,
      'description':
          'Champignons frais, poivrons croquants, olives noires et jambon de dinde.',
      'image':
          'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=700&q=80',
      'tag': '🍀 Généreuse',
    },
    'Margherita': {
      'baseExtra': 0,
      'description':
          'La classique : sauce tomate maison, double mozzarella fondante et origan.',
      'image':
          'https://images.unsplash.com/photo-1604068549290-dea0e4a305ca?auto=format&fit=crop&w=700&q=80',
      'tag': '🧀 Classique',
    },
    'Pepperoni': {
      'baseExtra': 4,
      'description':
          'Tranches de pepperoni grillées, mozzarella filante et sauce tomate épicée.',
      'image':
          'https://images.unsplash.com/photo-1628840042765-356cda07504e?auto=format&fit=crop&w=700&q=80',
      'tag': '🔥 Épicée',
    },
    'Poulet BBQ': {
      'baseExtra': 4,
      'description':
          'Émincé de poulet mariné, oignons caramélisés, poivrons et touche fumée.',
      'image':
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=700&q=80',
      'tag': '🍗 Gourmande',
    },
    'Végétarienne': {
      'baseExtra': 3,
      'description':
          'Un mélange coloré de légumes frais du marché sur une base mozzarella.',
      'image':
          'https://images.unsplash.com/photo-1593560708920-61dd98c46a4e?auto=format&fit=crop&w=700&q=80',
      'tag': '🥗 Fraîcheur',
    },
  };

  static const List<String> _toppingsPool = [
    'Thon',
    'Pepperoni',
    'Poulet',
    'Jambon / Dinde',
    'Champignons',
    'Oignons',
    'Olives noires',
    'Poivrons',
    'Extra Fromage',
  ];

  static const Map<String, int> _sizePrices = {
    'Small': 12,
    'Medium': 16,
    'Large': 20,
  };

  static const List<String> _crusts = [
    'Classique',
    'Fine',
    'Fourrée au fromage',
  ];

  final Random _rng = Random();
  late final AnimationController _diceController;

  bool _rolling = true;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _diceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
    _rollDice();
  }

  @override
  void dispose() {
    _diceController.dispose();
    super.dispose();
  }

  Future<void> _rollDice() async {
    setState(() {
      _rolling = true;
      _result = null;
    });

    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    final types = _recipes.keys.toList();
    final sizes = _sizePrices.keys.toList();

    final pizzaType = types[_rng.nextInt(types.length)];
    final size = sizes[_rng.nextInt(sizes.length)];
    final crust = _crusts[_rng.nextInt(_crusts.length)];

    final shuffled = [..._toppingsPool]..shuffle(_rng);
    final toppings = shuffled.take(2).toList();

    final recipe = _recipes[pizzaType]!;
    final price = _sizePrices[size]! +
        (recipe['baseExtra'] as int) +
        toppings.length * 2;

    setState(() {
      _result = {
        'pizzaType': pizzaType,
        'size': size,
        'crust': crust,
        'toppings': toppings,
        'recipe': recipe,
        'price': price,
      };
      _rolling = false;
    });
  }

  // Ouvre le formulaire "Commander" pré-rempli avec la pizza tirée au sort
  void _orderThisPizza() {
    final r = _result;
    if (r == null) return;

    final toppings = r['toppings'] as List<String>;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OrderScreen(
          onOrder: widget.onOrder,
          prefill: {
            'pizzaType': r['pizzaType'],
            'size': r['size'],
            'crust': r['crust'],
            'method': 'Delivery',
            'qty': 1,
            'toppings': toppings,
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text('Surprise Me'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2D2D2D),
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "🎲 Pizza Pete's • Surprise Me",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFC62828),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Laisse le hasard choisir ta pizza !',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _rolling ? _buildRolling() : _buildResult(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRolling() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          RotationTransition(
            turns: _diceController,
            child: const Text('🎲', style: TextStyle(fontSize: 64)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Le dé tourne... Préparation de ta surprise 🍕',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final r = _result;
    if (r == null) return const SizedBox.shrink();

    final recipe = r['recipe'] as Map<String, dynamic>;
    final toppings = r['toppings'] as List<String>;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Photo + tag
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.network(
                recipe['image'] as String,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 180,
                  color: const Color(0xFFFFF0F0),
                  child: const Center(
                    child: Text('🍕', style: TextStyle(fontSize: 56)),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    recipe['tag'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '🎉 ${r['pizzaType']}',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          recipe['description'] as String,
          style: TextStyle(color: Colors.grey[700], height: 1.35),
        ),
        const SizedBox(height: 12),

        // Spécifications
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _specPill('📏 Taille : ${r['size']}'),
            _specPill('🥖 Pâte : ${r['crust']}'),
            _specPill('🧀 Garnitures : ${toppings.join(', ')}'),
          ],
        ),
        const SizedBox(height: 14),

        // Prix
        Text(
          'Prix estimé : ${r['price']} DT',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFFC62828),
          ),
        ),
        const SizedBox(height: 16),

        // Boutons
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _orderThisPizza,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC62828),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Commander cette pizza 🍕',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 46,
          child: OutlinedButton(
            onPressed: _rollDice,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFC62828),
              side: const BorderSide(color: Color(0xFFC62828)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              '🎲 Relancer le dé',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _specPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}