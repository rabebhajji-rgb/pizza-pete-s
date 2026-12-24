import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'order_screen.dart';

class CartScreen extends StatefulWidget {
  final Map<String, int> cart;
  final List<Map<String, dynamic>> pizzas;
  final VoidCallback onCartUpdated;

  const CartScreen({
    super.key,
    required this.cart,
    required this.pizzas,
    required this.onCartUpdated,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _sending = false;

  Map<String, dynamic> _pizzaById(String id) {
    return widget.pizzas.firstWhere((p) => p['id'] == id);
  }

  double get _total {
    double total = 0;
    widget.cart.forEach((id, qty) {
      total += (_pizzaById(id)['price'] as double) * qty;
    });
    return total;
  }

  void _increase(String id) {
    setState(() => widget.cart[id] = (widget.cart[id] ?? 0) + 1);
    widget.onCartUpdated();
  }

  void _decrease(String id) {
    setState(() {
      final qty = widget.cart[id] ?? 0;
      if (qty <= 1) {
        widget.cart.remove(id);
      } else {
        widget.cart[id] = qty - 1;
      }
    });
    widget.onCartUpdated();
  }

  // Rouvre le configurateur et remplace la pizza du panier
  void _edit(String id) {
    final index = widget.pizzas.indexWhere((p) => p['id'] == id);
    final order = widget.pizzas[index]['order'] as Map<String, dynamic>;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderScreen(
          prefill: {...order, 'editing': true},
          onOrder: (pizza) {
            setState(() => widget.pizzas[index] = {...pizza, 'id': id});
            widget.onCartUpdated();
          },
        ),
      ),
    );
  }

  void _remove(String id) {
    setState(() => widget.cart.remove(id));
    widget.onCartUpdated();
  }

  // Transforme une ligne du panier en commande pour le backend
  Map<String, dynamic> _toOrderPayload(
      Map<String, dynamic> pizza, int cartQty) {
    final order = pizza['order'] as Map<String, dynamic>?;
    final price = (pizza['price'] as double) * cartQty;

    if (order != null) {
      // Pizza personnalisée / Surprise / Re-order
      return {
        ...order,
        'qty': (order['qty'] as int) * cartQty,
        'totalPrice': price,
      };
    }

    // Pizza du menu (sans configuration)
    return {
      'pizzaType': pizza['name'],
      'method': 'Delivery',
      'size': 'Medium',
      'crust': 'Classique',
      'qty': cartQty,
      'toppings': <String>[],
      'totalPrice': price,
      'isFavorite': false,
    };
  }

  Future<void> _order() async {
    if (_sending) return;
    setState(() => _sending = true);

    final total = _total;
    final entries = widget.cart.entries.toList();
    int failed = 0;
    String? lastError;

    for (final e in entries) {
      final pizza = _pizzaById(e.key);
      final result =
          await ApiService.createOrder(_toOrderPayload(pizza, e.value));
      if (result['success'] == true) {
        widget.cart.remove(e.key); // évite les doublons si on réessaie
      } else {
        failed++;
        lastError = result['message']?.toString();
      }
    }

    if (!mounted) return;
    setState(() => _sending = false);
    widget.onCartUpdated();

    if (failed > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lastError ?? 'Erreur lors de l\'envoi de la commande'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Commande confirmée 🍕'),
        content: Text(
          'Total : ${total.toStringAsFixed(1)} DT\n'
          'Votre commande arrive dans 30 minutes !',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.cart.entries.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text('Mon panier'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2D2D2D),
        elevation: 0,
      ),
      body: items.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('🛒', style: TextStyle(fontSize: 56)),
                  SizedBox(height: 12),
                  Text(
                    'Votre panier est vide',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final id = items[index].key;
                      final qty = items[index].value;
                      final pizza = _pizzaById(id);
                      final price = pizza['price'] as double;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                pizza['image'] as String,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 64,
                                  height: 64,
                                  color: const Color(0xFFFFF0F0),
                                  child: const Center(
                                    child: Text('🍕',
                                        style: TextStyle(fontSize: 26)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pizza['name'] as String,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${(price * qty).toStringAsFixed(1)} DT',
                                    style: const TextStyle(
                                      color: Color(0xFFC62828),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Quantité - / +
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () => _decrease(id),
                                ),
                                Text(
                                  '$qty',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  color: const Color(0xFFC62828),
                                  onPressed: () => _increase(id),
                                ),
                                if (pizza['order'] != null)
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    tooltip: 'Modifier',
                                    onPressed: () => _edit(id),
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  color: Colors.grey,
                                  onPressed: () => _remove(id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Total + bouton Commander
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
                              '${_total.toStringAsFixed(1)} DT',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFC62828),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _sending ? null : _order,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC62828),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _sending
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Text(
                                    'Commander',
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
}