import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import API from '../api';

export default function Account() {
  const navigate = useNavigate();

  const [profile, setProfile] = useState({
    firstName: '',
    lastName: '',
    email: '',
    phone: '',
    address: '',
    city: '',
    state: ''
  });
  const [orders, setOrders] = useState([]);
  const [completedIds, setCompletedIds] = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState('');

  useEffect(() => {
    const fetchData = async () => {
      try {
        const [profileRes, ordersRes] = await Promise.all([
          API.get('/auth/me'),
          API.get('/orders/my')
        ]);

        if (profileRes.data) {
          setProfile({
            firstName: profileRes.data.firstName || '',
            lastName: profileRes.data.lastName || '',
            email: profileRes.data.email || '',
            phone: profileRes.data.phone || '',
            address: profileRes.data.address || '',
            city: profileRes.data.city || '',
            state: profileRes.data.state || ''
          });
        }
        setOrders(ordersRes.data || []);
      } catch (err) {
        console.error(err);
      } finally {
        setLoading(false);
      }
    };

    fetchData();
  }, []);

  const handleProfileUpdate = async (e) => {
    e.preventDefault();
    setSaving(true);
    setMessage('');

    try {
      const res = await API.put('/auth/me', profile);
      localStorage.setItem('user', JSON.stringify(res.data));
      setMessage('✅ Informations mises à jour avec succès !');
    } catch (err) {
      setMessage('❌ Erreur lors de la mise à jour du profil.');
    } finally {
      setSaving(false);
    }
  };

  const handleToggleFavorite = async (orderId) => {
    try {
      const res = await API.put(`/orders/${orderId}/favorite`);
      const updatedOrder = res.data;

      setOrders((prev) =>
        prev.map((o) =>
          o._id === orderId
            ? { ...o, isFavorite: updatedOrder.isFavorite }
            : { ...o, isFavorite: updatedOrder.isFavorite ? false : o.isFavorite }
        )
      );
    } catch (err) {
      console.error(err);
    }
  };

  const handleReorder = (order) => {
    navigate('/order', { state: { prefill: order } });
  };

  const handleMarkCompleted = (orderId) => {
    setCompletedIds((prev) => [...prev, orderId]);
  };

  // Détermine l'état de la commande : En préparation, En livraison, ou Terminée
  const getOrderStatus = (order) => {
    if (completedIds.includes(order._id) || order.status === 'Terminée') {
      return {
        label: '✅ Terminée',
        bg: '#e8f5e9',
        color: '#2e7d32',
        isDone: true
      };
    }

    const created = order.createdAt ? new Date(order.createdAt).getTime() : 0;
    const elapsedMinutes = (Date.now() - created) / (1000 * 60);

    if (elapsedMinutes < 10) {
      return {
        label: '🔥 En préparation',
        bg: '#fff3e0',
        color: '#ef6c00',
        isDone: false
      };
    }

    if (elapsedMinutes < 35) {
      return {
        label: order.method === 'Delivery' ? '🛵 En livraison' : '🛍️ Prête à emporter',
        bg: '#e3f2fd',
        color: '#1565c0',
        isDone: false
      };
    }

    return {
      label: '✅ Terminée',
      bg: '#e8f5e9',
      color: '#2e7d32',
      isDone: true
    };
  };

  if (loading) {
    return <div style={{ padding: '40px', textAlign: 'center' }}>Chargement de votre compte...</div>;
  }

  return (
    <div style={{ maxWidth: '1150px', margin: '30px auto', padding: '0 20px' }}>
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(340px, 1fr))',
          gap: '28px',
          alignItems: 'start'
        }}
      >
        {/* Colonne Gauche : Informations personnelles */}
        <div
          style={{
            background: '#fff',
            padding: '28px',
            borderRadius: '20px',
            boxShadow: '0 10px 30px rgba(0,0,0,0.06)',
            border: '1px solid #f0ebe6'
          }}
        >
          <h2 style={{ marginTop: 0, color: '#d32f2f' }}>👤 Mes Informations</h2>

          {message && (
            <div
              style={{
                padding: '10px 14px',
                borderRadius: '10px',
                marginBottom: '16px',
                background: message.startsWith('✅') ? '#e8f5e9' : '#ffebee',
                color: message.startsWith('✅') ? '#2e7d32' : '#c62828',
                fontWeight: '600'
              }}
            >
              {message}
            </div>
          )}

          <form onSubmit={handleProfileUpdate} style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px' }}>
              <div>
                <label style={{ fontSize: '0.88rem', fontWeight: '600' }}>Prénom</label>
                <input
                  type="text"
                  value={profile.firstName}
                  onChange={(e) => setProfile({ ...profile, firstName: e.target.value })}
                  required
                  style={{ width: '100%', padding: '10px', borderRadius: '10px', border: '1px solid #ddd', marginTop: '4px' }}
                />
              </div>
              <div>
                <label style={{ fontSize: '0.88rem', fontWeight: '600' }}>Nom</label>
                <input
                  type="text"
                  value={profile.lastName}
                  onChange={(e) => setProfile({ ...profile, lastName: e.target.value })}
                  required
                  style={{ width: '100%', padding: '10px', borderRadius: '10px', border: '1px solid #ddd', marginTop: '4px' }}
                />
              </div>
            </div>

            <div>
              <label style={{ fontSize: '0.88rem', fontWeight: '600' }}>Email</label>
              <input
                type="email"
                value={profile.email}
                onChange={(e) => setProfile({ ...profile, email: e.target.value })}
                required
                style={{ width: '100%', padding: '10px', borderRadius: '10px', border: '1px solid #ddd', marginTop: '4px' }}
              />
            </div>

            <div>
              <label style={{ fontSize: '0.88rem', fontWeight: '600' }}>Téléphone (+216)</label>
              <input
                type="tel"
                value={profile.phone}
                onChange={(e) =>
                  setProfile({ ...profile, phone: e.target.value.replace(/\D/g, '') })
                }
                required
                maxLength={8}
                pattern="[234579][0-9]{7}"
                title="Numéro tunisien à 8 chiffres"
                placeholder="8 chiffres"
                style={{ width: '100%', padding: '10px', borderRadius: '10px', border: '1px solid #ddd', marginTop: '4px' }}
              />
            </div>

            <div>
              <label style={{ fontSize: '0.88rem', fontWeight: '600' }}>Adresse</label>
              <input
                type="text"
                value={profile.address}
                onChange={(e) => setProfile({ ...profile, address: e.target.value })}
                required
                style={{ width: '100%', padding: '10px', borderRadius: '10px', border: '1px solid #ddd', marginTop: '4px' }}
              />
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: '12px' }}>
              <div>
                <label style={{ fontSize: '0.88rem', fontWeight: '600' }}>Ville</label>
                <input
                  type="text"
                  value={profile.city}
                  onChange={(e) => setProfile({ ...profile, city: e.target.value })}
                  required
                  style={{ width: '100%', padding: '10px', borderRadius: '10px', border: '1px solid #ddd', marginTop: '4px' }}
                />
              </div>
              <div>
                <label style={{ fontSize: '0.88rem', fontWeight: '600' }}>État / Code</label>
                <input
                  type="text"
                  value={profile.state}
                  onChange={(e) => setProfile({ ...profile, state: e.target.value })}
                  required
                  style={{ width: '100%', padding: '10px', borderRadius: '10px', border: '1px solid #ddd', marginTop: '4px' }}
                />
              </div>
            </div>

            <button
              type="submit"
              disabled={saving}
              className="confirm-order-btn"
              style={{ marginTop: '8px' }}
            >
              {saving ? 'Enregistrement...' : 'Mettre à jour mon profil'}
            </button>
          </form>
        </div>

        {/* Colonne Droite : Historique & Suivi des commandes */}
        <div
          style={{
            background: '#fff',
            padding: '28px',
            borderRadius: '20px',
            boxShadow: '0 10px 30px rgba(0,0,0,0.06)',
            border: '1px solid #f0ebe6'
          }}
        >
          <h2 style={{ marginTop: 0, color: '#d32f2f' }}>
            📜 Historique &amp; Suivi des Commandes ({orders.length})
          </h2>

          {orders.length === 0 ? (
            <p style={{ color: '#666' }}>Aucune commande passée pour le moment.</p>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
              {orders.map((ord) => {
                const status = getOrderStatus(ord);
                const formattedDate = ord.createdAt
                  ? new Date(ord.createdAt).toLocaleString('fr-FR', {
                      day: '2-digit',
                      month: '2-digit',
                      year: 'numeric',
                      hour: '2-digit',
                      minute: '2-digit'
                    })
                  : '';

                return (
                  <div
                    key={ord._id}
                    style={{
                      border: ord.isFavorite ? '2px solid #d32f2f' : '1px solid #eee',
                      borderRadius: '16px',
                      padding: '16px',
                      background: ord.isFavorite ? '#fff9f8' : '#fafafa'
                    }}
                  >
                    {/* Ligne du haut : Date + Badge État */}
                    <div
                      style={{
                        display: 'flex',
                        justifyContent: 'space-between',
                        alignItems: 'center',
                        flexWrap: 'wrap',
                        gap: '8px',
                        marginBottom: '10px'
                      }}
                    >
                      <small style={{ color: '#777', fontWeight: '600' }}>
                        🕒 {formattedDate} • {ord.method === 'Delivery' ? '🛵 Livraison' : '🛍️ À emporter'}
                      </small>

                      <span
                        style={{
                          background: status.bg,
                          color: status.color,
                          padding: '4px 12px',
                          borderRadius: '999px',
                          fontSize: '0.82rem',
                          fontWeight: '700'
                        }}
                      >
                        {status.label}
                      </span>
                    </div>

                    {/* Détails de la pizza */}
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                      <div>
                        <strong style={{ fontSize: '1.08rem', color: '#222' }}>
                          {ord.qty}x {ord.pizzaType || 'Pizza'}
                        </strong>
                        <div style={{ fontSize: '0.9rem', color: '#555', marginTop: '2px' }}>
                          Taille : <strong>{ord.size}</strong> • Pâte : <strong>{ord.crust}</strong>
                        </div>
                        {ord.toppings && ord.toppings.length > 0 && (
                          <div style={{ fontSize: '0.85rem', color: '#666', marginTop: '4px' }}>
                            Suppléments : {ord.toppings.join(', ')}
                          </div>
                        )}
                      </div>

                      <div style={{ fontSize: '1.15rem', fontWeight: '800', color: '#2e7d32' }}>
                        {ord.totalPrice} DT
                      </div>
                    </div>

                    {/* Boutons d'actions : Favori, Re-order, Marquer reçue */}
                    <div
                      style={{
                        display: 'flex',
                        justifyContent: 'space-between',
                        alignItems: 'center',
                        flexWrap: 'wrap',
                        gap: '10px',
                        marginTop: '14px',
                        paddingTop: '12px',
                        borderTop: '1px solid #eaeaea'
                      }}
                    >
                      <button
                        type="button"
                        onClick={() => handleToggleFavorite(ord._id)}
                        style={{
                          background: ord.isFavorite ? '#ffebee' : '#fff',
                          color: ord.isFavorite ? '#d32f2f' : '#555',
                          border: `1px solid ${ord.isFavorite ? '#d32f2f' : '#ccc'}`,
                          borderRadius: '10px',
                          padding: '6px 12px',
                          fontWeight: '600',
                          cursor: 'pointer'
                        }}
                      >
                        {ord.isFavorite ? '❤️ Favorite' : '🤍 Mettre en favori'}
                      </button>

                      <div style={{ display: 'flex', gap: '8px' }}>
                        {!status.isDone && (
                          <button
                            type="button"
                            onClick={() => handleMarkCompleted(ord._id)}
                            style={{
                              background: '#e8f5e9',
                              color: '#2e7d32',
                              border: '1px solid #a5d6a7',
                              borderRadius: '10px',
                              padding: '6px 12px',
                              fontWeight: '600',
                              cursor: 'pointer'
                            }}
                          >
                            ✓ Reçue
                          </button>
                        )}

                        <button
                          type="button"
                          onClick={() => handleReorder(ord)}
                          style={{
                            background: '#d32f2f',
                            color: '#fff',
                            border: 'none',
                            borderRadius: '10px',
                            padding: '7px 14px',
                            fontWeight: '700',
                            cursor: 'pointer'
                          }}
                        >
                          🔁 Re-order
                        </button>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}