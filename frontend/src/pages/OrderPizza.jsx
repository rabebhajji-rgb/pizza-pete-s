import { useState, useEffect, useCallback } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import API from '../api';

const PIZZA_RECIPES = {
  'Neptune (Thon)': {
    baseExtra: 3,
    description: 'Sauce tomate, mozzarella, thon entier, oignons frais et olives noires.',
    image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=700&q=80',
    tag: '⭐ Best-seller'
  },
  '4 Saisons': {
    baseExtra: 5,
    description: 'Champignons frais, poivrons croquants, olives noires et jambon de dinde.',
    image: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=700&q=80',
    tag: '🍀 Généreuse'
  },
  'Margherita': {
    baseExtra: 0,
    description: 'La classique : sauce tomate maison, double mozzarella fondante et origan.',
    image: 'https://images.unsplash.com/photo-1604068549290-dea0e4a305ca?auto=format&fit=crop&w=700&q=80',
    tag: '🧀 Classique'
  },
  'Pepperoni': {
    baseExtra: 4,
    description: 'Tranches de pepperoni grillées, mozzarella filante et sauce tomate épicée.',
    image: 'https://images.unsplash.com/photo-1628840042765-356cda07504e?auto=format&fit=crop&w=700&q=80',
    tag: '🔥 Épicée'
  },
  'Poulet BBQ': {
    baseExtra: 4,
    description: 'Émincé de poulet mariné, oignons caramélisés, poivrons et touche fumée.',
    image: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=700&q=80',
    tag: '🍗 Gourmande'
  },
  'Végétarienne': {
    baseExtra: 3,
    description: 'Un mélange coloré de légumes frais du marché sur une base mozzarella.',
    image: 'https://images.unsplash.com/photo-1593560708920-61dd98c46a4e?auto=format&fit=crop&w=700&q=80',
    tag: '🥗 Fraîcheur'
  }
};

const SUPPLEMENTS_LIST = [
  { name: 'Thon', price: 2, isDrink: false },
  { name: 'Pepperoni', price: 2, isDrink: false },
  { name: 'Poulet', price: 2, isDrink: false },
  { name: 'Jambon / Dinde', price: 2, isDrink: false },
  { name: 'Champignons', price: 2, isDrink: false },
  { name: 'Oignons', price: 2, isDrink: false },
  { name: 'Olives noires', price: 2, isDrink: false },
  { name: 'Poivrons', price: 2, isDrink: false },
  { name: 'Extra Fromage', price: 2, isDrink: false },
  { name: 'Eau 0.5 L', price: 1, isDrink: true },
  { name: 'Eau 1 L', price: 2, isDrink: true },
  { name: 'Canette', price: 2.5, isDrink: true }
];

const SIZE_PRICES = { Small: 12, Medium: 16, Large: 20 };
const DELIVERY_FEE = 3;

const formatDT = (amount) =>
  Number.isInteger(amount) ? `${amount} DT` : `${amount.toFixed(3)} DT`;

export default function OrderPizza() {
  const location = useLocation();
  const navigate = useNavigate();

  const [pizzaType, setPizzaType] = useState('Neptune (Thon)');
  const [method, setMethod] = useState('Delivery');
  const [size, setSize] = useState('Medium');
  const [crust, setCrust] = useState('Classique');
  const [qty, setQty] = useState(1);

  const [toppings, setToppings] = useState([]);
  const [comment, setComment] = useState('');
  const [isFavorite, setIsFavorite] = useState(false);

  const [cart, setCart] = useState([]);
  const [submitting, setSubmitting] = useState(false);
  const [editingId, setEditingId] = useState(null);
  const [showDeliveryAnim, setShowDeliveryAnim] = useState(false);

  const generateRandomPizza = useCallback(() => {
    const types = Object.keys(PIZZA_RECIPES);
    const sizes = ['Small', 'Medium', 'Large'];
    const crusts = ['Classique', 'Fine', 'Fourrée au fromage'];
    const foodToppings = SUPPLEMENTS_LIST.filter((s) => !s.isDrink).map((s) => s.name);

    const randomType = types[Math.floor(Math.random() * types.length)];
    const randomSize = sizes[Math.floor(Math.random() * sizes.length)];
    const randomCrust = crusts[Math.floor(Math.random() * crusts.length)];

    // Tirer 2 garnitures aléatoires différentes
    const shuffled = [...foodToppings].sort(() => 0.5 - Math.random());
    const randomToppings = shuffled.slice(0, 2);

    setPizzaType(randomType);
    setSize(randomSize);
    setCrust(randomCrust);
    setQty(1);
    setToppings(randomToppings);
    setComment('🎲 Pizza générée via Surprise me !');
  }, []);

  useEffect(() => {
    if (location.state?.prefill) {
      const p = location.state.prefill;
      const validType = PIZZA_RECIPES[p.pizzaType] ? p.pizzaType : 'Neptune (Thon)';
      setPizzaType(validType);
      setMethod(p.method);
      setSize(p.size);
      setCrust(p.crust);
      setQty(p.qty);
      setToppings((p.toppings || []).filter((t) => !t.startsWith('📝')));
    } else if (location.state?.random) {
      generateRandomPizza();
    }
  }, [location.state, generateRandomPizza]);

  const handlePizzaTypeChange = (selectedType) => {
    setPizzaType(selectedType);
    setToppings([]);
  };

  const toggleTopping = (itemName) => {
    setToppings((prev) =>
      prev.includes(itemName) ? prev.filter((t) => t !== itemName) : [...prev, itemName]
    );
  };

  const selectedSupplementsTotal = toppings.reduce((sum, name) => {
    const found = SUPPLEMENTS_LIST.find((s) => s.name === name);
    return sum + (found ? found.price : 2);
  }, 0);

  const currentRecipe = PIZZA_RECIPES[pizzaType] || PIZZA_RECIPES['Neptune (Thon)'];
  const recipeExtra = currentRecipe.baseExtra || 0;
  const unitPrice = SIZE_PRICES[size] + recipeExtra + selectedSupplementsTotal;
  const currentPizzaSubtotal = unitPrice * qty;

  const deliveryCost = method === 'Delivery' ? DELIVERY_FEE : 0;

  const handleAddToCart = () => {
    const newItem = {
      id: Date.now(),
      pizzaType,
      size,
      crust,
      qty,
      toppings: [...toppings],
      comment: comment.trim(),
      subtotal: currentPizzaSubtotal,
      isFavorite,
      image: currentRecipe.image
    };
    setCart((prev) =>
      editingId
        ? prev.map((item) => (item.id === editingId ? { ...newItem, id: editingId } : item))
        : [...prev, newItem]
    );
    setEditingId(null);
    setQty(1);
    setToppings([]);
    setComment('');
    setIsFavorite(false);
  };

  const handleEditItem = (item) => {
    setEditingId(item.id);
    setPizzaType(item.pizzaType);
    setSize(item.size);
    setCrust(item.crust);
    setQty(item.qty);
    setToppings([...item.toppings]);
    setComment(item.comment);
    setIsFavorite(item.isFavorite);
  };

  const handleRemoveFromCart = (id) => {
    if (id === editingId) setEditingId(null);
    setCart((prev) => prev.filter((item) => item.id !== id));
  };

  const pizzasTotal = cart.length > 0
    ? cart.reduce((sum, item) => sum + item.subtotal, 0)
    : currentPizzaSubtotal;

  const grandTotal = pizzasTotal + deliveryCost;

  const handleConfirmAll = async (e) => {
    e.preventDefault();
    setSubmitting(true);

    const itemsToOrder = cart.length > 0
      ? cart
      : [{
          pizzaType,
          size,
          crust,
          qty,
          toppings,
          comment: comment.trim(),
          subtotal: currentPizzaSubtotal,
          isFavorite
        }];

    try {
      await Promise.all(
        itemsToOrder.map((item, idx) => {
          const finalToppings = item.comment
            ? [...item.toppings, `📝 Note: ${item.comment}`]
            : item.toppings;

          const itemFinalPrice = idx === 0 ? item.subtotal + deliveryCost : item.subtotal;

          return API.post('/orders', {
            pizzaType: item.pizzaType,
            method,
            size: item.size,
            crust: item.crust,
            qty: item.qty,
            toppings: finalToppings,
            totalPrice: itemFinalPrice,
            isFavorite: item.isFavorite
          });
        })
      );

      if (method === 'Delivery') {
        setShowDeliveryAnim(true);
        setTimeout(() => {
          navigate('/account');
        }, 4000);
      } else {
        alert(`${itemsToOrder.length} pizza(s) commandée(s) à emporter avec succès ! 🛍️`);
        navigate('/account');
      }
    } catch {
      alert('Erreur lors de la validation de la commande');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="order-page-container">
      {/* Overlay Animation Moteur de Livraison */}
      {showDeliveryAnim && (
        <div className="delivery-modal-overlay">
          <div className="delivery-modal-card">
            <div className="delivery-road-scene">
              <div className="delivery-moto">🛵💨</div>
              <div className="delivery-house">🏠</div>
              <div className="delivery-road-line" />
            </div>
            <h2>Livraison en cours ! 🍕</h2>
            <p>
              Votre commande est confirmée ! Notre livreur Pizza Pete&apos;s est en route vers votre adresse.
            </p>
            <div className="delivery-progress-bar">
              <div className="delivery-progress-fill" />
            </div>
            <button
              type="button"
              className="confirm-order-btn"
              onClick={() => navigate('/account')}
            >
              Suivre ma commande →
            </button>
          </div>
        </div>
      )}

      <div className="order-header" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px' }}>
        <div>
          <h1>Composer ma Commande 🍕</h1>
          <p>Choisis ta pizza, ajoute des suppléments ou boissons, laisse un commentaire et valide.</p>
        </div>
        <button
          type="button"
          onClick={generateRandomPizza}
          style={{
            background: '#fff3e0',
            color: '#d32f2f',
            border: '2px solid #d32f2f',
            borderRadius: '12px',
            padding: '10px 16px',
            fontWeight: '700',
            cursor: 'pointer'
          }}
        >
          🎲 Surprise me (Aléatoire)
        </button>
      </div>

      <form onSubmit={handleConfirmAll} className="order-layout">
        {/* Colonne Gauche */}
        <div className="order-main">
          {/* 1. Choix Pizza */}
          <section className="order-section">
            <h2>1. Choisis ta Pizza</h2>
            <div className="pizza-cards-grid">
              {Object.entries(PIZZA_RECIPES).map(([name, info]) => {
                const isSelected = pizzaType === name;
                const displayPrice = SIZE_PRICES[size] + info.baseExtra;

                return (
                  <div
                    key={name}
                    className={`pizza-choice-card ${isSelected ? 'selected' : ''}`}
                    onClick={() => handlePizzaTypeChange(name)}
                  >
                    <div
                      className="pizza-choice-img"
                      style={{ backgroundImage: `url(${info.image})` }}
                    >
                      <span className="pizza-choice-tag">{info.tag}</span>
                      {isSelected && <span className="pizza-selected-check">✓</span>}
                    </div>

                    <div className="pizza-choice-body">
                      <h3>{name}</h3>
                      <p>{info.description}</p>
                      <div className="pizza-choice-price">
                        <span>{displayPrice} DT</span>
                        <small>({size})</small>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          </section>

          {/* 2. Taille, Pâte & Livraison */}
          <section className="order-section">
            <h2>2. Taille, Pâte & Mode de réception</h2>

            <div className="options-block">
              <label className="section-label">Taille de la pizza :</label>
              <div className="pill-options-grid">
                {Object.entries(SIZE_PRICES).map(([s, price]) => (
                  <button
                    key={s}
                    type="button"
                    className={`pill-option ${size === s ? 'active' : ''}`}
                    onClick={() => setSize(s)}
                  >
                    <strong>{s}</strong>
                    <span>Base {price} DT</span>
                  </button>
                ))}
              </div>
            </div>

            <div className="options-two-cols">
              <div className="options-block">
                <label className="section-label">Type de pâte :</label>
                <div className="pill-options-grid">
                  {['Classique', 'Fine', 'Fourrée au fromage'].map((c) => (
                    <button
                      key={c}
                      type="button"
                      className={`pill-option ${crust === c ? 'active' : ''}`}
                      onClick={() => setCrust(c)}
                    >
                      <strong>{c}</strong>
                    </button>
                  ))}
                </div>
              </div>

              <div className="options-block">
                <label className="section-label">Mode de réception (pour toute la commande) :</label>
                <div className="pill-options-grid">
                  <button
                    type="button"
                    className={`pill-option ${method === 'Delivery' ? 'active' : ''}`}
                    onClick={() => setMethod('Delivery')}
                  >
                    <strong>🛵 Livraison</strong>
                    <span>+3 DT frais</span>
                  </button>
                  <button
                    type="button"
                    className={`pill-option ${method === 'CarryOut' ? 'active' : ''}`}
                    onClick={() => setMethod('CarryOut')}
                  >
                    <strong>🛍️ À emporter</strong>
                    <span>Gratuit (0 DT)</span>
                  </button>
                </div>
              </div>
            </div>
          </section>

          {/* 3. Suppléments & Boissons */}
          <section className="order-section">
            <h2>3. Suppléments & Boissons</h2>
            <p className="section-hint">
              Coche uniquement les suppléments ou boissons que tu souhaites ajouter.
            </p>
            <div className="toppings-chips-grid">
              {SUPPLEMENTS_LIST.map((item) => {
                const checked = toppings.includes(item.name);

                return (
                  <button
                    key={item.name}
                    type="button"
                    className={`topping-chip ${checked ? 'checked' : ''}`}
                    onClick={() => toggleTopping(item.name)}
                  >
                    <span>
                      {checked ? '✅' : item.isDrink ? '🥤' : '➕'} {item.name}
                    </span>
                    <small>+{formatDT(item.price)}</small>
                  </button>
                );
              })}
            </div>
          </section>

          {/* 4. Commentaire */}
          <section className="order-section">
            <h2>4. Commentaire / Instructions spéciales 📝</h2>
            <textarea
              className="order-comment-box"
              placeholder="Ex: Sans oignons, bien cuite, couper en 8 parts, sonner à l'interphone..."
              value={comment}
              onChange={(e) => setComment(e.target.value)}
            />
          </section>
        </div>

        {/* Colonne Droite : Résumé & Panier */}
        <aside className="order-summary-card">
          <div
            className="summary-cover"
            style={{ backgroundImage: `url(${currentRecipe.image})` }}
          />
          <div className="summary-body">
            <h3>Pizza sélectionnée</h3>
            <div className="summary-pizza-title">{pizzaType}</div>
            <p className="summary-meta">
              {size} • Pâte {crust}
            </p>

            <div className="summary-toppings">
              <strong>Suppléments & Boissons :</strong>
              <p>{toppings.length > 0 ? toppings.join(', ') : 'Aucun supplément'}</p>
              {comment.trim() && (
                <p className="summary-note-preview">📝 <em>{comment.trim()}</em></p>
              )}
            </div>

            <div className="summary-qty-row">
              <span>Quantité :</span>
              <div className="qty-controls">
                <button type="button" onClick={() => setQty((q) => Math.max(1, q - 1))}>−</button>
                <span>{qty}</span>
                <button type="button" onClick={() => setQty((q) => q + 1)}>+</button>
              </div>
            </div>

            <label className="fav-checkbox-label">
              <input
                type="checkbox"
                checked={isFavorite}
                onChange={(e) => setIsFavorite(e.target.checked)}
              />
              <span>Enregistrer comme favorite ❤️</span>
            </label>

            <button
              type="button"
              className="add-to-cart-btn"
              onClick={handleAddToCart}
            >
              {editingId ? '✔ Enregistrer la modification' : '+ Ajouter au panier'} ({formatDT(currentPizzaSubtotal)}) 🛒
            </button>

            {cart.length > 0 && (
              <div className="cart-box">
                <h4>🛒 Mon Panier ({cart.length})</h4>
                <div className="cart-items-list">
                  {cart.map((item) => (
                    <div key={item.id} className="cart-item-row">
                      <div>
                        <strong>
                          {item.qty}x {item.pizzaType} {item.isFavorite ? '❤️' : ''}
                        </strong>
                        <small>
                          {item.size} • {item.crust} • {formatDT(item.subtotal)}
                        </small>
                        {item.comment && (
                          <small style={{ display: 'block', color: '#b71c1c' }}>
                            📝 {item.comment}
                          </small>
                        )}
                      </div>
                      <button
                        type="button"
                        className="remove-cart-btn"
                        onClick={() => handleEditItem(item)}
                        title="Modifier"
                      >
                        ✏️
                      </button>
                      <button
                        type="button"
                        className="remove-cart-btn"
                        onClick={() => handleRemoveFromCart(item.id)}
                        title="Retirer du panier"
                      >
                        🗑️
                      </button>
                    </div>
                  ))}
                </div>
              </div>
            )}

            <div className="delivery-fee-row">
              <span>🛵 Frais de livraison :</span>
              <strong>{deliveryCost > 0 ? `+${formatDT(deliveryCost)}` : 'Gratuit (0 DT)'}</strong>
            </div>

            <div className="summary-total-box">
              <span>Total à payer</span>
              <strong>{formatDT(grandTotal)}</strong>
            </div>

            <button type="submit" className="confirm-order-btn" disabled={submitting || editingId !== null}>
              {submitting
                ? 'Validation...'
                : cart.length > 0
                ? `Confirmer les ${cart.length} pizza(s) 🍕`
                : 'Confirmer la commande 🍕'}
            </button>
          </div>
        </aside>
      </form>
    </div>
  );
}