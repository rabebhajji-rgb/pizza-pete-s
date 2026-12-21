import { BrowserRouter as Router, Routes, Route, Link, useNavigate, useLocation } from 'react-router-dom';
import Login from './pages/Login';
import Register from './pages/Register';
import Home from './pages/Home';
import OrderPizza from './pages/OrderPizza';
import Account from './pages/Account';
import Surprise from './pages/Surprise';
import './App.css';

function Navbar() {
  const navigate = useNavigate();
  const location = useLocation();
  const token = localStorage.getItem('token');

  if (location.pathname === '/' || location.pathname === '/register') {
    return null;
  }

  const handleLogout = () => {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    navigate('/');
  };

  return (
    <nav className="navbar">
      <div style={{ fontWeight: '800', fontSize: '1.25rem', color: '#d32f2f' }}>
        🍕 Pizza Pete&apos;s
      </div>
      <div>
        <Link to="/home">Accueil</Link>
        <Link to="/order">Commander</Link>
        <Link to="/surprise">Surprise me 🎲</Link>
        <Link to="/account">Mon Compte</Link>
        {token && <button onClick={handleLogout}>Déconnexion</button>}
      </div>
    </nav>
  );
}

export default function App() {
  return (
    <Router>
      <Navbar />
      <Routes>
        <Route path="/" element={<Login />} />
        <Route path="/register" element={<Register />} />
        <Route path="/home" element={<Home />} />
        <Route path="/order" element={<OrderPizza />} />
        <Route path="/surprise" element={<Surprise />} />
        <Route path="/account" element={<Account />} />
      </Routes>
    </Router>
  );
}