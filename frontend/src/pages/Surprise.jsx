import { useState, useEffect, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';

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

const TOPPINGS_POOL = [
  'Thon',
  'Pepperoni',
  'Poulet',
  'Jambon / Dinde',
  'Champignons',
  'Oignons',
  'Olives noires',
  'Poivrons',
  'Extra Fromage'
];

const SIZE_PRICES = { Small: 12, Medium: 16, Large: 20 };

export default function Surprise() {
  const navigate = useNavigate();
  const [rolling, setRolling] = useState(true);
  const [result, setResult] = useState(null);

  const rollDice = useCallback(() => {
    setRolling(true);
    setResult(null);

    setTimeout(() => {
      const types = Object.keys(PIZZA_RECIPES);
      const sizes = ['Small', 'Medium', 'Large'];
      const crusts = ['Classique', 'Fine', 'Fourrée au fromage'];

      const pizzaType = types[Math.floor(Math.random() * types.length)];
      const size = sizes[Math.floor(Math.random() * sizes.length)];
      const crust = crusts[Math.floor(Math.random() * crusts.length)];

      const shuffled = [...TOPPINGS_POOL].sort(() => 0.5 - Math.random());
      const toppings = shuffled.slice(0, 2);

      const recipe = PIZZA_RECIPES[pizzaType];
      const estimatedPrice = SIZE_PRICES[size] + recipe.baseExtra + toppings.length * 2;

      setResult({
        pizzaType,
        size,
        crust,
        qty: 1,
        method: 'Delivery',
        toppings,
        recipe,
        estimatedPrice
      });
      setRolling(false);
    }, 1800);
  }, []);

  useEffect(() => {
    rollDice();
  }, [rollDice]);

  const handleOrderThisPizza = () => {
    if (!result) return;
    navigate('/order', {
      state: {
        prefill: {
          pizzaType: result.pizzaType,
          method: result.method,
          size: result.size,
          crust: result.crust,
          qty: 1,
          toppings: result.toppings
        }
      }
    });
  };

  return (
    <div className="surprise-page-container">
      <div className="surprise-card">
        <span className="home-badge">🎲 Pizza Pete&apos;s • Surprise Me</span>
        <h1>Laisse le hasard choisir ta pizza !</h1>

        {rolling ? (
          <div className="dice-rolling-box">
            <div className="dice-spinner">🎲</div>
            <p className="dice-rolling-text">Le dé tourne... Préparation de ta surprise 🍕</p>
          </div>
        ) : (
          result && (
            <div className="surprise-result-box">
              <div
                className="surprise-pizza-banner"
                style={{ backgroundImage: `url(${result.recipe.image})` }}
              >
                <span className="pizza-choice-tag">{result.recipe.tag}</span>
              </div>

              <h2>🎉 {result.pizzaType}</h2>
              <p className="surprise-desc">{result.recipe.description}</p>

              <div className="surprise-specs">
                <span className="spec-pill">📏 Taille : <strong>{result.size}</strong></span>
                <span className="spec-pill">🥖 Pâte : <strong>{result.crust}</strong></span>
                <span className="spec-pill">
                  🧀 Garnitures : <strong>{result.toppings.join(', ')}</strong>
                </span>
              </div>

              <div className="surprise-price-tag">
                Prix estimé : <strong>{result.estimatedPrice} DT</strong>
              </div>

              <div className="surprise-actions">
                <button
                  type="button"
                  className="confirm-order-btn"
                  onClick={handleOrderThisPizza}
                >
                  Commander cette pizza 🍕
                </button>
                <button
                  type="button"
                  className="dice-reroll-btn"
                  onClick={rollDice}
                >
                  🎲 Relancer le dé
                </button>
              </div>
            </div>
          )
        )}
      </div>
    </div>
  );
}