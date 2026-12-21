const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const authRoutes = require('./routes/auth');
const orderRoutes = require('./routes/orders');

const app = express();

// Middlewares
app.use(cors());
app.use(express.json());

// Routes
app.get('/', (req, res) => {
  res.send("API Pizza Pete's fonctionne !");
});
app.use('/api/auth', authRoutes);
app.use('/api/orders', orderRoutes);

// Connexion à MongoDB et lancement du serveur
const PORT = process.env.PORT || 5000;

mongoose.connect(process.env.MONGO_URI)
  .then(() => {
    console.log('✅ Connecté à MongoDB avec succès !');
    app.listen(PORT, () => console.log(`🚀 Serveur lancé sur http://localhost:${PORT}`));
  })
  .catch((err) => {
    console.error('❌ Erreur de connexion MongoDB:', err.message);
  });