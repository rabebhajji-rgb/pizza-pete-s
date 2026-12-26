import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import API from '../api';

const img = (id) => `https://images.unsplash.com/${id}?auto=format&fit=crop&w=500&q=80`;

const PIZZAS = [
  { id: '1', name: 'Margherita Royale', category: 'Végétariennes', price: 16, rating: 4.8,
    description: 'Sauce tomate maison, mozzarella fondante, basilic frais.',
    image: img('photo-1574071318508-1cdbab80d002') },
  { id: '2', name: 'La Royale Feu de Bois', category: 'Spéciales', price: 24, rating: 4.9,
    description: 'Viande hachée, champignons, olives noires, double fromage.',
    image: img('photo-1513104890138-7c749659a591') },
  { id: '3', name: 'Neptune', category: 'Classiques', price: 18.5, rating: 4.7,
    description: 'Thon, sauce tomate, mozzarella, câpres et olives.',
    image: img('photo-1565299624946-b28f40a0ae38') },
  { id: '4', name: '4 Saisons', category: 'Classiques', price: 22, rating: 4.8,
    description: 'Jambon, champignons, artichauts, poivrons et mozzarella.',
    image: img('photo-1595854341625-f33ee10dbf94') }
];

const CATEGORIES = ['Toutes', 'Classiques', 'Spéciales', 'Végétariennes'];

const CSS = `
.mh { max-width: 720px; margin: 0 auto; padding: 16px 16px 110px; color: #1a1a1a; }
.mh button { font-family: inherit; cursor: pointer; }
.mh-banner { display: flex; align-items: center; justify-content: space-between; padding: 24px;
  border-radius: 20px; color: #fff; background: linear-gradient(135deg, #c62828, #ff7043);
  box-shadow: 0 6px 14px rgba(198,40,40,.25); }
.mh-badge { background: rgba(255,255,255,.2); border-radius: 20px; padding: 4px 10px; font-size: 12px; font-weight: 600; }
.mh-banner h2 { color: #fff; font-size: 20px; line-height: 1.3; margin: 12px 0 0; }
.mh-emoji { font-size: 52px; }
.mh-actions { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin: 14px 0 20px; }
.mh-btn { height: 48px; border-radius: 14px; border: 1px solid #c62828; background: #fff; color: #c62828; font-weight: 700; }
.mh-btn.full { grid-column: 1 / -1; }
.mh-btn.red { background: #c62828; color: #fff; }
.mh-chips { display: flex; gap: 8px; overflow-x: auto; }
.mh-chip { white-space: nowrap; border: 1px solid #ddd; background: #fff; color: #2d2d2d; border-radius: 20px; padding: 8px 14px; font-weight: 600; }
.mh-chip.on { background: #c62828; border-color: #c62828; color: #fff; }
.mh-card, .mh-row { display: flex; gap: 14px; background: #fff; border-radius: 18px; padding: 12px;
  margin-bottom: 14px; box-shadow: 0 4px 12px rgba(0,0,0,.04); }
.mh-card img { width: 90px; height: 90px; border-radius: 14px; object-fit: cover; }
.mh-info { flex: 1; min-width: 0; }
.mh-line { display: flex; justify-content: space-between; align-items: center; gap: 8px; }
.mh-info p { font-size: 13px; color: #757575; margin: 6px 0 10px; }
.mh-price { color: #c62828; font-weight: 800; }
.mh-plus { width: 32px; height: 32px; border: none; border-radius: 10px; background: #c62828; color: #fff; font-size: 20px; }
.mh-bar { position: fixed; left: 0; right: 0; bottom: 0; background: #fff; padding: 12px 16px 16px; box-shadow: 0 -4px 12px rgba(0,0,0,.06); }
.mh-bar button { display: flex; justify-content: space-between; align-items: center; width: 100%; max-width: 688px;
  margin: 0 auto; height: 52px; padding: 0 18px; border: none; border-radius: 14px; background: #c62828; color: #fff; font-weight: 700; }
.mh-msg { background: #2d2d2d; color: #fff; border-radius: 12px; padding: 10px 14px; margin-bottom: 14px; }
.mh-row { align-items: center; justify-content: space-between; }
.mh-qty button { border: 1px solid #c62828; background: #fff; color: #c62828; border-radius: 8px; width: 28px; height: 28px; margin: 0 6px; }
`;

export default function Home() {
  const navigate = useNavigate();
  const [category, setCategory] = useState('Toutes');
  const [message, setMessage] = useState('');
  const [showCart, setShowCart] = useState(false);
  const [sending, setSending] = useState(false);
  const [cart, setCart] = useState(() => {
    try {
      return JSON.parse(localStorage.getItem('cart')) || {};
    } catch {
      return {};
    }
  });

  // Le panier reste en mémoire quand on change de page
  useEffect(() => {
    localStorage.setItem('cart', JSON.stringify(cart));
  }, [cart]);

  const items = PIZZAS.filter((p) => cart[p.id]);
  const totalItems = items.reduce((sum, p) => sum + cart[p.id], 0);
  const total = items.reduce((sum, p) => sum + p.price * cart[p.id], 0);
  const visible = PIZZAS.filter((p) => category === 'Toutes' || p.category === category);

  const changeQty = (id, delta) =>
    setCart((prev) => {
      const next = { ...prev, [id]: (prev[id] || 0) + delta };
      if (next[id] <= 0) delete next[id];
      return next;
    });

  const addToCart = (pizza) => {
    changeQty(pizza.id, 1);
    setMessage(`${pizza.name} ajoutée au panier !`);
  };

  const reorderFavorite = async () => {
    try {
      const { data } = await API.get('/orders/my');
      const fav = (data || []).find((o) => o.isFavorite);
      if (fav) navigate('/order', { state: { prefill: fav } });
      else setMessage('Aucune pizza favorite pour le moment.');
    } catch {
      setMessage('Erreur lors du chargement de ta favorite.');
    }
  };

  const sendOrder = async () => {
    setSending(true);
    setMessage('');
    try {
      for (const p of items) {
        const qty = cart[p.id];
        await API.post('/orders', {
          pizzaType: p.name,
          method: 'Delivery',
          size: 'Medium',
          crust: 'Classique',
          qty,
          toppings: [],
          totalPrice: p.price * qty,
          isFavorite: false
        });
        // On retire la ligne envoyée pour éviter les doublons
        setCart((prev) => {
          const next = { ...prev };
          delete next[p.id];
          return next;
        });
      }
      setShowCart(false);
      setMessage('Commande confirmée 🍕 Elle arrive dans 30 minutes !');
    } catch (err) {
      setMessage(err.response?.data?.message || 'Erreur lors de la commande.');
    } finally {
      setSending(false);
    }
  };

  return (
    <div className="mh">
      <style>{CSS}</style>

      <div className="mh-banner">
        <div>
          <span className="mh-badge">🔥 Four à bois</span>
          <h2>Chaudes &amp; croustillantes<br />chez toi en 30 min !</h2>
        </div>
        <span className="mh-emoji">🍕</span>
      </div>

      <div className="mh-actions">
        <button className="mh-btn red" onClick={() => navigate('/order')}>🍕 Commander</button>
        <button className="mh-btn" onClick={() => navigate('/surprise')}>🎲 Surprise Me</button>
        <button className="mh-btn full" onClick={reorderFavorite}>⭐ Re-order my fave</button>
      </div>

      {message && <div className="mh-msg">{message}</div>}

      <div className="mh-chips">
        {CATEGORIES.map((c) => (
          <button key={c} className={`mh-chip ${c === category ? 'on' : ''}`} onClick={() => setCategory(c)}>
            {c}
          </button>
        ))}
      </div>

      <h3>Nos Pizzas</h3>
      {visible.map((p) => (
        <div key={p.id} className="mh-card">
          <img src={p.image} alt={p.name} />
          <div className="mh-info">
            <div className="mh-line">
              <strong>{p.name}</strong>
              <small>⭐ {p.rating}</small>
            </div>
            <p>{p.description}</p>
            <div className="mh-line">
              <span className="mh-price">{p.price.toFixed(1)} DT</span>
              <button className="mh-plus" onClick={() => addToCart(p)} aria-label={`Ajouter ${p.name}`}>+</button>
            </div>
          </div>
        </div>
      ))}

      {showCart && totalItems > 0 && (
        <div>
          <h3>Mon panier</h3>
          {items.map((p) => (
            <div key={p.id} className="mh-row">
              <strong>{p.name}</strong>
              <span className="mh-qty">
                <button onClick={() => changeQty(p.id, -1)}>−</button>
                {cart[p.id]}
                <button onClick={() => changeQty(p.id, 1)}>+</button>
              </span>
              <span className="mh-price">{(p.price * cart[p.id]).toFixed(1)} DT</span>
            </div>
          ))}
          <button className="mh-btn red" style={{ width: '100%' }} disabled={sending} onClick={sendOrder}>
            {sending ? 'Envoi...' : 'Commander'}
          </button>
        </div>
      )}

      {totalItems > 0 && (
        <div className="mh-bar">
          <button onClick={() => setShowCart(!showCart)}>
            <span>{totalItems}</span>
            <span>{showCart ? 'Fermer le panier' : 'Voir mon panier'}</span>
            <span>{total.toFixed(1)} DT</span>
          </button>
        </div>
      )}
    </div>
  );
}
