import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'cart_screen.dart';
import 'surprise_screen.dart';
import 'order_screen.dart';
import 'history_screen.dart';
import 'account_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'Toutes';
  final List<String> _categories = [
    'Toutes',
    'Classiques',
    'Spéciales',
    'Végétariennes',
  ];

  // Liste provisoire (ba3d nrabtouha b ApiService.getPizzas() mel backend)
  final List<Map<String, dynamic>> _pizzas = [
    {
      'id': '1',
      'name': 'Margherita Royale',
      'category': 'Végétariennes',
      'description': 'Sauce tomate maison, mozzarella fondante, basilic frais.',
      'price': 16.0,
      'rating': 4.8,
      'image':
          'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=500&q=80',
    },
    {
      'id': '2',
      'name': 'La Royale Feu de Bois',
      'category': 'Spéciales',
      'description': 'Viande hachée, champignons, olives noires, double fromage.',
      'price': 24.0,
      'rating': 4.9,
      'image':
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=500&q=80',
    },
    {
      'id': '3',
      'name': 'Neptune',
      'category': 'Classiques',
      'description': 'Thon, sauce tomate, mozzarella, câpres et olives.',
      'price': 18.5,
      'rating': 4.7,
      'image':
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=500&q=80',
    },
    {
      'id': '4',
      'name': '4 Saisons',
      'category': 'Classiques',
      'description': 'Jambon, champignons, artichauts, poivrons et mozzarella.',
      'price': 22.0,
      'rating': 4.8,
      'image':
          'https://images.unsplash.com/photo-1595854341625-f33ee10dbf94?auto=format&fit=crop&w=500&q=80',
    },
  ];

  // Pizzas personnalisées / Surprise / Re-order ajoutées au panier
  final List<Map<String, dynamic>> _surprisePizzas = [];

  // Panier simple en mémoire (clé = id pizza, valeur = quantité)
  final Map<String, int> _cart = {};

  List<Map<String, dynamic>> get _allPizzas => [..._pizzas, ..._surprisePizzas];

  // ===== Accueil identique au web =====
  List<Map<String, dynamic>> _orders = [];
  String _firstName = '';

  @override
  void initState() {
    super.initState();
    _loadHome();
  }

  Future<void> _loadHome() async {
    final me = await ApiService.getMe();
    final result = await ApiService.getOrders();
    if (!mounted) return;
    setState(() {
      if (me['success'] == true) {
        _firstName = (me['data']['firstName'] ?? '').toString();
      }
      if (result['success'] == true) {
        _orders = result['data'] as List<Map<String, dynamic>>;
      }
    });
  }

  void _reorder(Map<String, dynamic> order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            OrderScreen(onOrder: _addSurpriseToCart, prefill: order),
      ),
    );
  }

  Widget _homeButton(String label, VoidCallback onTap, {bool outline = false}) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: outline ? Colors.white : const Color(0xFFD32F2F),
          foregroundColor: outline ? const Color(0xFFD32F2F) : Colors.white,
          side: const BorderSide(color: Color(0xFFD32F2F), width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _homeCard(String photo, String tag, String title, List<Widget> body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Image.network(
                'https://images.unsplash.com/$photo?auto=format&fit=crop&w=800&q=80',
                height: 230,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(height: 150),
              ),
              Positioned(
                left: 10,
                top: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(tag,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ...body,
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _homeContent() {
    Map<String, dynamic>? fav;
    for (final o in _orders) {
      if (o['isFavorite'] == true) {
        fav = o;
        break;
      }
    }
    final grey = TextStyle(fontSize: 13, color: Colors.grey[600]);

    return [
      Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFC62828), Color(0xFFFF7043)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("🍕 Pizza Pete's • Fraîche & Artisanale",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Text('Bienvenue${_firstName.isEmpty ? '' : ', $_firstName'} !',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text(
                'Prépare ta pizza sur mesure, recommande ta favorite en un clic ou laisse-toi tenter par une pizza surprise.',
                style: TextStyle(color: Colors.white, fontSize: 13)),
            const SizedBox(height: 14),
            _homeButton('Commander maintenant 🍕', _openOrder),
            const SizedBox(height: 10),
            _homeButton('Surprise me 🎲', _openSurprise, outline: true),
          ],
        ),
      ),
      _homeCard('photo-1574071318508-1cdbab80d002', '🔥 Carte complète',
          'Nouvelle Commande', [
        Text(
            'Choisis parmi nos recettes signatures, sélectionne ta taille, ta pâte et tes boissons.',
            style: grey),
        const SizedBox(height: 12),
        _homeButton('Composer ma pizza →', _openOrder),
      ]),
      _homeCard('photo-1628840042765-356cda07504e', '❤️ Favorite',
          'Ma Pizza Favorite', [
        if (fav != null) ...[
          Text('${fav['pizzaType']}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Text('${fav['size']} • Pâte ${fav['crust']}', style: grey),
          Text('${fav['totalPrice']} DT',
              style: const TextStyle(
                  color: Color(0xFFC62828), fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          _homeButton('Re-order my fave 🔁', _reorderFavorite),
        ] else ...[
          Text(
              "Tu n'as pas encore enregistré de pizza favorite. Coche le cœur lors de ta prochaine commande !",
              style: grey),
          const SizedBox(height: 12),
          _homeButton('Créer ma favorite', _openOrder, outline: true),
        ],
      ]),
      _homeCard(
          'photo-1513104890138-7c749659a591', '🎲 Aléatoire', 'Surprise me !', [
        Text(
            "Pas d'inspiration ? Génère automatiquement une pizza aléatoire (recette, taille, pâte et garnitures).",
            style: grey),
        const SizedBox(height: 12),
        _homeButton('Générer une surprise 🎲', _openSurprise),
      ]),
      _homeCard('photo-1565299624946-b28f40a0ae38', '🕒 Historique',
          'Commandes Récentes', [
        if (_orders.isEmpty) ...[
          Text('Aucune commande passée pour le moment.', style: grey),
          const SizedBox(height: 12),
          _homeButton('Passer ma 1ère commande', _openOrder, outline: true),
        ] else ...[
          for (final o in _orders.take(3))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${o['qty']}x ${o['pizzaType']}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${o['size']} • ${o['totalPrice']} DT'),
              trailing: IconButton(
                icon: const Icon(Icons.replay),
                color: const Color(0xFFC62828),
                onPressed: () => _reorder(o),
              ),
            ),
          _homeButton("Voir tout l'historique", _openHistory, outline: true),
        ],
      ]),
    ];
  }

  int get _totalItems => _cart.values.fold(0, (sum, qty) => sum + qty);

  double get _totalPrice {
    double total = 0;
    _cart.forEach((id, qty) {
      final pizza = _allPizzas.firstWhere((p) => p['id'] == id);
      total += (pizza['price'] as double) * qty;
    });
    return total;
  }

  List<Map<String, dynamic>> get _filteredPizzas {
    if (_selectedCategory == 'Toutes') return _pizzas;
    return _pizzas.where((p) => p['category'] == _selectedCategory).toList();
  }

  void _showAdded(String name) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name ajoutée au panier !'),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xFF2D2D2D),
      ),
    );
  }

  void _addToCart(Map<String, dynamic> pizza) {
    setState(() {
      final id = pizza['id'] as String;
      _cart[id] = (_cart[id] ?? 0) + 1;
    });
    _showAdded('${pizza['name']}');
  }

  // Ajoute une pizza personnalisée (Commander / Surprise / Re-order) au panier
  void _addSurpriseToCart(Map<String, dynamic> pizza) {
    setState(() {
      _surprisePizzas.add(pizza);
      _cart[pizza['id'] as String] = 1;
    });
    _showAdded('${pizza['name']}');
  }

  void _openOrder() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderScreen(onOrder: _addSurpriseToCart),
      ),
    );
  }

  void _openSurprise() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SurpriseScreen(onOrder: _addSurpriseToCart),
      ),
    );
  }

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoryScreen(onOrder: _addSurpriseToCart),
      ),
    );
  }

  void _openAccount() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AccountScreen()),
    );
  }

  Future<void> _reorderFavorite() async {
    final result = await ApiService.getFavoriteOrder();
    if (!mounted) return;

    if (result['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']?.toString() ?? 'Erreur'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final fav = result['data'] as Map<String, dynamic>?;
    if (fav == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Aucune pizza favorite. Coche "Enregistrer comme ma pizza favorite" en commandant.',
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderScreen(
          onOrder: _addSurpriseToCart,
          prefill: fav, // pizzaType, size, crust, method, qty, toppings
        ),
      ),
    );
  }

  // Ouvre la page panier (utilisée par l'icône AppBar et la barre du bas)
  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(
          cart: _cart,
          pizzas: _allPizzas,
          onCartUpdated: () => setState(() {}),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
      _loadHome();
    });
  }

  Future<void> _handleLogout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text('🍕', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Pizza Pete's",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFD32F2F),
                  ),
                ),
                Text(
                  'Pizzaiolo artisanal',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Icône Panier avec badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Color(0xFF2D2D2D),
                ),
                onPressed: _openCart,
              ),
              if (_totalItems > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFC62828),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_totalItems',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Menu (historique, compte, déconnexion)
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.account_circle_outlined,
              color: Color(0xFF2D2D2D),
            ),
            tooltip: 'Menu',
            onSelected: (value) {
              if (value == 'history') _openHistory();
              if (value == 'account') _openAccount();
              if (value == 'logout') _handleLogout();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'history',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.receipt_long_outlined),
                  title: Text('Historique'),
                ),
              ),
              PopupMenuItem(
                value: 'account',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.person_outline),
                  title: Text('Mon compte'),
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.logout_rounded, color: Color(0xFFC62828)),
                  title: Text(
                    'Déconnexion',
                    style: TextStyle(color: Color(0xFFC62828)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._homeContent().map((w) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: w))),
              ],
            ),
          ),

          // ===== 5. BARRE PANIER EN BAS (si non vide) =====
          if (_totalItems > 0)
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
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _openCart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC62828),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$_totalItems',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Text(
                          'Voir mon panier',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_totalPrice.toStringAsFixed(1)} DT',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPizzaCard(Map<String, dynamic> pizza) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          // Photo pizza
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              pizza['image'] as String,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 90,
                height: 90,
                color: const Color(0xFFFFF0F0),
                child: const Center(
                  child: Text('🍕', style: TextStyle(fontSize: 32)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Détails
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pizza['name'] as String,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A1A1A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.star_rounded,
                        color: Colors.amber, size: 16),
                    Text(
                      ' ${pizza['rating']}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  pizza['description'] as String,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.grey[600],
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${(pizza['price'] as double).toStringAsFixed(1)} DT',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFC62828),
                      ),
                    ),
                    InkWell(
                      onTap: () => _addToCart(pizza),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC62828),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}