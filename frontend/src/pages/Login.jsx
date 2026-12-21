import { useState, useEffect } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import API from '../api';

const PIZZA_SLIDES = [
  {
    image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=1000&q=80',
    title: 'La Royale au Feu de Bois',
    subtitle: 'Pâte pétrie chaque matin, mozzarella fondante et garnitures fraîches.'
  },
  {
    image: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=1000&q=80',
    title: 'Margherita Authentique',
    subtitle: 'Sauce tomate maison, basilic frais et huile d’olive extra vierge.'
  },
  {
    image: 'https://images.unsplash.com/photo-1628840042765-356cda07504e?auto=format&fit=crop&w=1000&q=80',
    title: 'Pepperoni Croustillante',
    subtitle: 'Généreusement garnie et livrée bien chaude en moins de 30 min.'
  }
];

export default function Login() {
  const [form, setForm] = useState({ email: '', password: '' });
  const [error, setError] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [currentSlide, setCurrentSlide] = useState(0);
  const navigate = useNavigate();

  // Changement automatique des images toutes les 4 secondes
  useEffect(() => {
    const timer = setInterval(() => {
      setCurrentSlide((prev) => (prev + 1) % PIZZA_SLIDES.length);
    }, 4000);
    return () => clearInterval(timer);
  }, []);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      const { data } = await API.post('/auth/login', form);
      localStorage.setItem('token', data.token);
      localStorage.setItem('user', JSON.stringify(data.user));
      navigate('/home');
    } catch (err) {
      setError(err.response?.data?.message || 'Email ou mot de passe incorrect');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="auth-wrapper">
      <div className="auth-card">
        {/* Partie Gauche : Slider Photos Dynamique */}
        <div className="auth-slider">
          {PIZZA_SLIDES.map((slide, index) => (
            <div
              key={index}
              className={`slide-item ${index === currentSlide ? 'active' : ''}`}
              style={{ backgroundImage: `url(${slide.image})` }}
            />
          ))}

          <div className="auth-slider-overlay">
            <div className="floating-badges">
              <span className="pill-badge">🔥 Four à bois</span>
              <span className="pill-badge">⭐ 4.9 (1.2k avis)</span>
            </div>

            <div className="slide-caption">
              <h2>{PIZZA_SLIDES[currentSlide].title}</h2>
              <p>{PIZZA_SLIDES[currentSlide].subtitle}</p>

              {/* Points de navigation du slider */}
              <div className="slider-dots">
                {PIZZA_SLIDES.map((_, idx) => (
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

        {/* Partie Droite : Formulaire de Connexion */}
        <div className="auth-form-section">
          <div className="brand-header">
            <span className="brand-logo">🍕</span>
            <div>
              <h1>Pizza Pete's</h1>
              <span className="brand-tag">Artisan Pizzaiolo</span>
            </div>
          </div>

          <h2>Bon retour ! 👋</h2>
          <p className="auth-subtitle">Connecte-toi pour commander ou retrouver ta pizza favorite.</p>

          {error && <div className="auth-error">⚠️ {error}</div>}

          <form onSubmit={handleSubmit} className="auth-form">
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
              <label>Mot de passe</label>
              <div className="password-field">
                <input
                  type={showPassword ? 'text' : 'password'}
                  placeholder="••••••••"
                  required
                  value={form.password}
                  onChange={(e) => setForm({ ...form, password: e.target.value })}
                />
                <button
                  type="button"
                  className="toggle-pwd-btn"
                  onClick={() => setShowPassword(!showPassword)}
                >
                  {showPassword ? '🙈' : '👁️'}
                </button>
              </div>
            </div>

            <button type="submit" className="auth-submit-btn" disabled={loading}>
              {loading ? 'Connexion en cours...' : 'Se connecter →'}
            </button>
          </form>

          <p className="auth-footer">
            Pas encore de compte ? <Link to="/register">Créer un compte gratuitement</Link>
          </p>
        </div>
      </div>
    </div>
  );
}