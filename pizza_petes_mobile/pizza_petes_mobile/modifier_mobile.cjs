const fs = require('fs');
const cartFile = 'lib/screens/cart_screen.dart';
const orderFile = 'lib/screens/order_screen.dart';

const read = (f) => fs.readFileSync(f, 'utf8');
const originals = { [cartFile]: read(cartFile), [orderFile]: read(orderFile) };
const codes = {};
for (const f in originals) codes[f] = originals[f].replace(/\r\n/g, '\n');

if (codes[cartFile].includes('_edit(')) {
  console.log('Le bouton Modifier existe deja. Rien a faire.');
  process.exit(0);
}

function change(file, search, build) {
  const found = typeof search === 'string' ? codes[file].includes(search) : search.test(codes[file]);
  if (!found) {
    console.log('ERREUR dans ' + file + ' : passage introuvable -> ' + search);
    console.log('Aucune modification enregistree.');
    process.exit(1);
  }
  codes[file] = codes[file].replace(search, build);
}

change(cartFile, "import '../services/api_service.dart';", (m) => m + "\nimport 'order_screen.dart';");

change(cartFile, 'void _remove(String id) {', (m) => `// Rouvre le configurateur et remplace la pizza du panier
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

  ${m}`);

change(cartFile, /IconButton\(\s*icon: const Icon\(Icons\.delete_outline\),/, (m) => `if (pizza['order'] != null)
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    tooltip: 'Modifier',
                                    onPressed: () => _edit(id),
                                  ),
                                ${m}`);

change(orderFile, "final qty = p['qty'];", (m) => `final phone = p['phone'] as String?;
    if (phone != null) _phoneController.text = phone;
    final comment = p['comment'] as String?;
    if (comment != null) _commentController.text = comment;
    if (p['editing'] == true) _isFavorite = p['isFavorite'] == true;

    ${m}`);

change(orderFile, "'phone': _method == 'Livraison' ? phone : null,",
  (m) => m + "\n        'comment': _commentController.text.trim(),");

change(orderFile, /child: const Text\(\s*'Ajouter au panier 🍕',/, () => `child: Text(
                        widget.prefill?['editing'] == true
                            ? 'Enregistrer la modification ✔'
                            : 'Ajouter au panier 🍕',`);

for (const f in codes) {
  fs.writeFileSync(f + '.bak', originals[f]);
  fs.writeFileSync(f, codes[f]);
}
console.log('OK : bouton Modifier ajoute au mobile.');
