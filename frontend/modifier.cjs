const fs = require('fs');
const file = 'src/pages/OrderPizza.jsx';
const original = fs.readFileSync(file, 'utf8');
let code = original.replace(/\r\n/g, '\n');

if (code.includes('editingId')) {
  console.log('Le bouton Modifier existe deja. Rien a faire.');
  process.exit(0);
}

function change(search, build) {
  if (typeof search === 'string' ? !code.includes(search) : !search.test(code)) {
    console.log('ERREUR : passage introuvable -> ' + search);
    console.log('Aucune modification enregistree.');
    process.exit(1);
  }
  code = code.replace(search, build);
}

change('const [submitting, setSubmitting] = useState(false);',
  (m) => m + '\n  const [editingId, setEditingId] = useState(null);');

change('setCart((prev) => [...prev, newItem]);', () =>
  `setCart((prev) =>
      editingId
        ? prev.map((item) => (item.id === editingId ? { ...newItem, id: editingId } : item))
        : [...prev, newItem]
    );
    setEditingId(null);`);

change('const handleRemoveFromCart = (id) => {', (m) =>
  `const handleEditItem = (item) => {
    setEditingId(item.id);
    setPizzaType(item.pizzaType);
    setSize(item.size);
    setCrust(item.crust);
    setQty(item.qty);
    setToppings([...item.toppings]);
    setComment(item.comment);
    setIsFavorite(item.isFavorite);
  };

  ${m}
    if (id === editingId) setEditingId(null);`);

change('+ Ajouter au panier (',
  () => "{editingId ? '✔ Enregistrer la modification' : '+ Ajouter au panier'} (");

change(/<button\s+type="button"\s+className="remove-cart-btn"/, (m) =>
  `<button
                        type="button"
                        className="remove-cart-btn"
                        onClick={() => handleEditItem(item)}
                        title="Modifier"
                      >
                        ✏️
                      </button>
                      ${m}`);

change('disabled={submitting}', () => 'disabled={submitting || editingId !== null}');

fs.writeFileSync(file + '.bak', original);
fs.writeFileSync(file, code);
console.log('OK : bouton Modifier ajoute.');
