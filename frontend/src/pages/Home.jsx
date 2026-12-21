import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import API from '../api';

export default function Home() {
  const [favoriteOrder, setFavoriteOrder] = useState(null);
  const [recentOrders, setRecentOrders] = useState([]);
  const navigate = useNavigate();

  const user = JSON.parse(localStorage.getItem('user') || '{}');

  useEffect(() => {
    API.get('/orders/my')
      .then((res) => {
        const orders = res.data || [];
        setRecentOrders(orders.slice(0, 3));
        const fav = orders.find((o) => o.isFavorite);
        if (fav) setFavoriteOrder(fav);
      })
      .catch((err) => console.error(err));
  }, []);

  const handleReorder = (order) => {
    navigate('/order', { state: { prefill: order } });
  };

  const handleSurpriseMe = () => {
    navigate('/surprise');
  };

  return (
    <div className="home-container">
      {/* Bannière Hero */}
      <div className="home-hero">
        <div className="home-hero-content">
          <span className="home-badge">🍕 Pizza Pete&apos;s • Fraîche &amp; Artisanale</span>
          <h1>Bienvenue{user.firstName ? `, ${user.firstName}` : ''} !</h1>
          <p>
            Prépare ta pizza sur mesure, recommande ta favorite en un clic ou laisse-toi tenter par une pizza surprise.
          </p>
          <div className="home-hero-actions" style={{ display: 'flex', gap: '12px', flexWrap: 'wrap' }}>
            <button
              type="button"
              className="btn-primary-hero"
              onClick={() => navigate('/order')}
            >
              Commander maintenant 🍕
            </button>
            <button
              type="button"
              className="btn-primary-hero"
              style={{ background: '#ffffff', color: '#d32f2f', border: '2px solid #d32f2f' }}
              onClick={handleSurpriseMe}
            >
              Surprise me 🎲
            </button>
          </div>
        </div>
      </div>

      {/* Grille des Quick Options */}
      <div className="home-grid">
        {/* Carte 1 : Nouvelle Commande */}
        <div className="home-card">
          <div
            className="home-card-img"
            style={{
              backgroundImage:
                "url('https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=800&q=80')"
            }}
          >
            <span className="card-tag">🔥 Carte complète</span>
          </div>
          <div className="home-card-body">
            <h3>Nouvelle Commande</h3>
            <p>
              Choisis parmi nos recettes signatures, sélectionne ta taille, ta pâte et tes boissons.
            </p>
            <button
              type="button"
              className="home-btn primary"
              onClick={() => navigate('/order')}
            >
              Composer ma pizza →
            </button>
          </div>
        </div>

        {/* Carte 2 : Re-order my fave */}
        <div className="home-card">
          <div
            className="home-card-img"
            style={{
              backgroundImage:
                "url('https://images.unsplash.com/photo-1628840042765-356cda07504e?auto=format&fit=crop&w=800&q=80')"
            }}
          >
            <span className="card-tag fav">❤️ Favorite</span>
          </div>
          <div className="home-card-body">
            <h3>Ma Pizza Favorite</h3>
            {favoriteOrder ? (
              <>
                <div className="fav-details">
                  <strong>{favoriteOrder.pizzaType}</strong>
                  <span>
                    {favoriteOrder.size} • Pâte {favoriteOrder.crust}
                  </span>
                  <span className="fav-price">{favoriteOrder.totalPrice} DT</span>
                </div>
                <button
                  type="button"
                  className="home-btn primary"
                  onClick={() => handleReorder(favoriteOrder)}
                >
                  Re-order my fave 🔁
                </button>
              </>
            ) : (
              <>
                <p>
                  Tu n&apos;as pas encore enregistré de pizza favorite. Coche le cœur lors de ta prochaine commande !
                </p>
                <button
                  type="button"
                  className="home-btn outline"
                  onClick={() => navigate('/order')}
                >
                  Créer ma favorite
                </button>
              </>
            )}
          </div>
        </div>

        {/* Carte 3 : Surprise me (Pizza aléatoire) */}
        <div className="home-card">
          <div
            className="home-card-img"
            style={{
              backgroundImage:
                "url('https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=800&q=80')"
            }}
          >
            <span className="card-tag">🎲 Aléatoire</span>
          </div>
          <div className="home-card-body">
            <h3>Surprise me !</h3>
            <p>
              Pas d&apos;inspiration ? Génère automatiquement une pizza aléatoire (recette, taille, pâte et garnitures).
            </p>
            <button
              type="button"
              className="home-btn primary"
              onClick={handleSurpriseMe}
            >
              Générer une surprise 🎲
            </button>
          </div>
        </div>

        {/* Carte 4 : Commandes Récentes */}
        <div className="home-card">
          <div
            className="home-card-img"
            style={{
              backgroundImage:
                "url('https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=800&q=80')"
            }}
          >
            <span className="card-tag">🕒 Historique</span>
          </div>
          <div className="home-card-body">
            <h3>Commandes Récentes</h3>
            {recentOrders.length > 0 ? (
              <>
                <div className="recent-orders-list">
                  {recentOrders.map((ord) => (
                    <div key={ord._id} className="recent-order-row">
                      <div>
                        <strong>
                          {ord.qty}x {ord.pizzaType}
                        </strong>
                        <small>
                          {ord.size} • {ord.totalPrice} DT
                        </small>
                      </div>
                      <button
                        type="button"
                        className="mini-reorder-btn"
                        onClick={() => handleReorder(ord)}
                        title="Recommander"
                      >
                        🔁
                      </button>
                    </div>
                  ))}
                </div>
                <button
                  type="button"
                  className="home-btn outline"
                  onClick={() => navigate('/account')}
                >
                  Voir tout l&apos;historique
                </button>
              </>
            ) : (
              <>
                <p>Aucune commande passée pour le moment. Lance-toi avec ta première pizza !</p>
                <button
                  type="button"
                  className="home-btn outline"
                  onClick={() => navigate('/order')}
                >
                  Passer ma 1ère commande
                </button>
              </>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
