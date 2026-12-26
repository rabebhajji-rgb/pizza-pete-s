import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'order_screen.dart';

class HistoryScreen extends StatefulWidget {
  // Appelée quand une pizza est ajoutée au panier depuis l'historique
  final void Function(Map<String, dynamic> pizza) onOrder;

  const HistoryScreen({super.key, required this.onOrder});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const Color _red = Color(0xFFC62828);

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _orders = [];
  final Set<String> _done = {}; // commandes marquées "Reçue"

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    final result = await ApiService.getOrders();
    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        _orders = result['data'] as List<Map<String, dynamic>>;
        _loading = false;
        _error = null;
      });
    } else {
      setState(() {
        _error = result['message']?.toString() ?? 'Erreur';
        _loading = false;
      });
    }
  }

  Future<void> _toggleFavorite(Map<String, dynamic> order) async {
    final id = order['_id']?.toString();
    if (id == null) return;

    final result = await ApiService.toggleFavorite(id);
    if (!mounted) return;

    if (result['success'] == true) {
      // On recharge pour être sûr d'avoir l'état exact du serveur
      await _load(showSpinner: false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']?.toString() ?? 'Erreur'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _reorder(Map<String, dynamic> order) async {
    bool added = false;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderScreen(
          prefill: order, // pizzaType, size, crust, method, qty, toppings
          onOrder: (pizza) {
            added = true;
            widget.onOrder(pizza);
          },
        ),
      ),
    );

    // Si la pizza a été ajoutée au panier, on retourne à l'accueil
    if (added && mounted) Navigator.pop(context);
  }

  // ---------- Helpers ----------

  String _sizeLabel(String? s) {
    switch (s) {
      case 'Small':
        return 'Petit';
      case 'Medium':
        return 'Moyen';
      case 'Large':
        return 'Grand';
      default:
        return s ?? '';
    }
  }

  String _methodLabel(String? m) {
    switch (m) {
      case 'Delivery':
        return 'Livraison';
      case 'CarryOut':
        return 'À emporter';
      default:
        return m ?? '';
    }
  }

  String _price(dynamic v) {
    final d = (v is num) ? v.toDouble() : 0.0;
    return d == d.roundToDouble() ? d.toStringAsFixed(0) : d.toStringAsFixed(1);
  }

  String _date(dynamic v) {
    final d = DateTime.tryParse(v?.toString() ?? '')?.toLocal();
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  // Même calcul que sur le web
  String _status(Map<String, dynamic> order) {
    if (_done.contains(order['_id']?.toString()) ||
        order['status'] == 'Terminée') {
      return '✅ Terminée';
    }
    final created = DateTime.tryParse(order['createdAt']?.toString() ?? '');
    final minutes =
        created == null ? 999 : DateTime.now().difference(created).inMinutes;
    if (minutes < 10) return '🔥 En préparation';
    if (minutes < 35) {
      return order['method'] == 'Delivery'
          ? '🛵 En livraison'
          : '🛍️ Prête à emporter';
    }
    return '✅ Terminée';
  }

  // Couleur de l'état selon le texte renvoyé par le backend
  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('termin') ||
        s.contains('complete') ||
        s.contains('livrée') ||
        s.contains('livree')) {
      return Colors.green;
    }
    if (s.contains('emporter') ||
        s.contains('livraison') || s.contains('delivery')) {
      return Colors.blue;
    }
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text('Historique des commandes'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2D2D2D),
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _load,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    if (_orders.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🧾', style: TextStyle(fontSize: 56)),
              SizedBox(height: 12),
              Text(
                'Aucune commande pour le moment',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _orders.length,
        itemBuilder: (context, index) => _buildCard(_orders[index]),
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> order) {
    final toppings = (order['toppings'] is List)
        ? (order['toppings'] as List).map((e) => e.toString()).toList()
        : <String>[];
    final qty = order['qty'] ?? 1;
    final isFav = order['isFavorite'] == true;
    final status = _status(order);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  order['pizzaType']?.toString() ?? 'Pizza',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: isFav ? 'Retirer des favoris' : 'Ajouter aux favoris',
                icon: Icon(
                  isFav ? Icons.star_rounded : Icons.star_border_rounded,
                  color: isFav ? Colors.amber : Colors.grey,
                ),
                onPressed: () => _toggleFavorite(order),
              ),
            ],
          ),
          Text(
            '${_sizeLabel(order['size']?.toString())} • '
            '${order['crust'] ?? ''} • '
            '${_methodLabel(order['method']?.toString())} • x$qty',
            style: TextStyle(fontSize: 12.5, color: Colors.grey[700]),
          ),
          if (toppings.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              toppings.join(', '),
              style: TextStyle(fontSize: 12.5, color: Colors.grey[600]),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${_price(order['totalPrice'])} DT',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _red,
                ),
              ),
              const SizedBox(width: 10),
              if (status.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _statusColor(status),
                    ),
                  ),
                ),
              const Spacer(),
              Text(
                _date(order['createdAt']),
                style: TextStyle(fontSize: 11.5, color: Colors.grey[500]),
              ),
            ],
          ),
          if (!status.contains('Terminée'))
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () =>
                    setState(() => _done.add(order['_id'].toString())),
                icon: const Icon(Icons.check, color: Colors.green),
                label: const Text('Reçue',
                    style: TextStyle(color: Colors.green)),
              ),
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () => _reorder(order),
              style: ElevatedButton.styleFrom(
                backgroundColor: _red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Re-order',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}