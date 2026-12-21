import { useState, useEffect } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import API from '../api';

const REGISTER_SLIDES = [
  {
    image: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=1000&q=80',
    title: 'Rejoins la famille Pizza Pete’s',
    subtitle: 'Crée ton compte en quelques secondes et sauvegarde tes pizzas favorites.'
  },
  {
    image: 'https://images.unsplash.com/photo-1593560708920-61dd98c46a4e?auto=format&fit=crop&w=1000&q=80',
    title: 'Des recettes artisanales',
    subtitle: 'Neptune, 4 Saisons ou 100% sur mesure : c’est toi le chef.'
  },
  {
    image: 'https://images.unsplash.com/photo-1571407970349-bc81e7e96d47?auto=format&fit=crop&w=1000&q=80',
    title: 'Commande en 1 clic',
    subtitle: 'Retrouve ton historique et recommande ta pizza préférée instantanément.'
  }
];

export default function Register() {
  const [form, setForm] = useState({
    firstName: '',
    lastName: '',
    email: '',
    phone: '',
    password: '',
    address: '',
    city: '',
    state: ''
  });
  const [error, setError] = useState('');
  const [passwordHint, setPasswordHint] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [currentSlide, setCurrentSlide] = useState(0);
  const navigate = useNavigate();

  // Diaporama automatique toutes les 4 secondes
  useEffect(() => {
    const timer = setInterval(() => {
      setCurrentSlide((prev) => (prev + 1) % REGISTER_SLIDES.length);
    }, 4000);
    return () => clearInterval(timer);
  }, []);

  // Vérifie ce qu'il manque dans le mot de passe et retourne un message clair
  const getMissingPasswordMessage = (pwd) => {
    const missing = [];
    if (pwd.length < 8) missing.push('au moins 8 caractères');
    if (!/[A-Z]/.test(pwd)) missing.push('une majuscule (A-Z)');
    if (!/[a-z]/.test(pwd)) missing.push('une minuscule (a-z)');
    if (!/[0-9]/.test(pwd)) missing.push('un chiffre (0-9)');
    if (!/[!@#$%^&*(),.?":{}|<>_\-\\[\]\/+=~`$]/.test(pwd)) missing.push('un caractère spécial ($!@#...)');

    if (missing.length === 0) return '';
    return `Mot de passe incomplet : il manque ${missing.join(', ')}.`;
  };

  const handlePasswordChange = (value) => {
    setForm({ ...form, password: value });
    if (passwordHint) {
      setPasswordHint(getMissingPasswordMessage(value));
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');

    const missingMsg = getMissingPasswordMessage(form.password);
    if (missingMsg) {
      setPasswordHint(missingMsg);
      return;
    }

    setLoading(true);
    try {
      const { data } = await API.post('/auth/register', form);
      localStorage.setItem('token', data.token);
      localStorage.setItem('user', JSON.stringify(data.user));
      navigate('/home');
    } catch (err) {
      setError(
        err.response?.data?.message ||
        err.response?.data?.error ||
        `Erreur réseau : ${err.message} (Vérifie que le backend tourne sur le port 5000)`
      );
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="auth-wrapper">
      <div className="auth-card">
        {/* Partie Gauche : Slider Photos Dynamique */}
        <div className="auth-slider">
          {REGISTER_SLIDES.map((slide, index) => (
            <div
              key={index}
              className={`slide-item ${index === currentSlide ? 'active' : ''}`}
              style={{ backgroundImage: `url(${slide.image})` }}
            />
          ))}

          <div className="auth-slider-overlay">
            <div className="floating-badges">
              <span className="pill-badge">🎁 Inscription gratuite</span>
              <span className="pill-badge">⚡ Livraison rapide</span>
            </div>

            <div className="slide-caption">
              <h2>{REGISTER_SLIDES[currentSlide].title}</h2>
              <p>{REGISTER_SLIDES[currentSlide].subtitle}</p>

              <div className="slider-dots">
                {REGISTER_SLIDES.map((_, idx) => (
                  <button
                    key={idx}
                    type="button"
                    className={`dot ${idx === currentSlide ? 'active' : ''}`}
                    onClick={() => setCurrentSlide(idx)}
                    aria-label={`Image ${idx + 1}`}
                  />
                ))}
              </div>
            </div>
          </div>
        </div>

        {/* Partie Droite : Formulaire d'inscription */}
        <div className="auth-form-section">
          <div className="brand-header">
            <span className="brand-logo">🍕</span>
            <div>
              <h1>Pizza Pete's</h1>
              <span className="brand-tag">Nouveau Membre</span>
            </div>
          </div>

          <h2>Créer un compte ✨</h2>
          <p className="auth-subtitle">Remplis tes informations pour commencer à commander.</p>

          {error && <div className="auth-error">⚠️ {error}</div>}

          <form onSubmit={handleSubmit} className="auth-form">
            <div className="input-row">
              <div className="input-group">
                <label>Prénom</label>
                <input
                  placeholder="Ex: Ahmed"
                  required
                  value={form.firstName}
                  onChange={(e) => setForm({ ...form, firstName: e.target.value })}
                />
              </div>

              <div className="input-group">
                <label>Nom</label>
                <input
                  placeholder="Ex: Ben Ali"
                  required
                  value={form.lastName}
                  onChange={(e) => setForm({ ...form, lastName: e.target.value })}
                />
              </div>
            </div>

            <div className="input-group">
              <label>Adresse Email</label>
              <input
                type="email"
                placeholder="exemple@email.com"
                required
                value={form.email}
                onChange={(e) => setForm({ ...form, email: e.target.value })}
              />
            </div>

            <div className="input-group">
              <label>Téléphone (+216)</label>
              <input
                type="tel"
                placeholder="8 chiffres"
                required
                maxLength={8}
                pattern="[234579][0-9]{7}"
                title="Numéro tunisien à 8 chiffres"
                value={form.phone}
                onChange={(e) => setForm({ ...form, phone: e.target.value.replace(/\D/g, '') })}
              />
            </div>

            <div className="input-group">
              <label>Mot de passe</label>
              <div className="password-field">
                <input
                  type={showPassword ? 'text' : 'password'}
                  placeholder="Choisis un mot de passe sécurisé"
                  required
                  value={form.password}
                  onBlur={() => {
                    if (form.password) {
                      setPasswordHint(getMissingPasswordMessage(form.password));
                    }
                  }}
                  onChange={(e) => handlePasswordChange(e.target.value)}
                />
                <button
                  type="button"
                  className="toggle-pwd-btn"
                  onClick={() => setShowPassword(!showPassword)}
                >
                  {showPassword ? '🙈' : '👁️'}
                </button>
              </div>
              {passwordHint && <p className="pwd-warning-comment">⚠️ {passwordHint}</p>}
            </div>

            <div className="input-group">
              <label>Adresse de livraison</label>
              <input
                placeholder="Rue, numéro d'immeuble..."
                required
                value={form.address}
                onChange={(e) => setForm({ ...form, address: e.target.value })}
              />
            </div>

            <div className="input-row">
              <div className="input-group">
                <label>Ville</label>
                <input
                  placeholder="Ex: Sousse"
                  required
                  value={form.city}
                  onChange={(e) => setForm({ ...form, city: e.target.value })}
                />
              </div>

              <div className="input-group">
                <label>Gouvernorat / Région</label>
                <input
                  placeholder="Ex: Sousse"
                  required
                  value={form.state}
                  onChange={(e) => setForm({ ...form, state: e.target.value })}
                />
              </div>
            </div>

            <button type="submit" className="auth-submit-btn" disabled={loading}>
              {loading ? 'Création du compte...' : "S'inscrire →"}
            </button>
          </form>

          <p className="auth-footer">
            Déjà inscrit ? <Link to="/">Se connecter</Link>
          </p>
        </div>
      </div>
    </div>
  );
}