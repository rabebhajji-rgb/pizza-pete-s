const express = require('express');
const router = express.Router();
const Order = require('../models/Order');
const auth = require('../middleware/authMiddleware');

// POST /api/orders - Créer une commande
router.post('/', auth, async (req, res) => {
  try {
    const { pizzaType, method, size, crust, qty, toppings, totalPrice, isFavorite } = req.body;

    if (isFavorite) {
      await Order.updateMany({ user: req.user.id }, { isFavorite: false });
    }

    const newOrder = new Order({
      user: req.user.id,
      pizzaType: pizzaType || 'Neptune (Thon)',
      method,
      size,
      crust,
      qty,
      toppings,
      totalPrice,
      isFavorite: Boolean(isFavorite)
    });

    const savedOrder = await newOrder.save();
    res.status(201).json(savedOrder);
  } catch (err) {
    res.status(500).json({ message: 'Erreur lors de la création de la commande' });
  }
});

// GET /api/orders et /api/orders/my - Historique des commandes de l'utilisateur
const getUserOrders = async (req, res) => {
  try {
    const orders = await Order.find({ user: req.user.id }).sort({ createdAt: -1 });
    res.json(orders);
  } catch (err) {
    res.status(500).json({ message: 'Erreur lors de la récupération des commandes' });
  }
};

router.get('/', auth, getUserOrders);
router.get('/my', auth, getUserOrders);

// PUT /api/orders/:id/favorite - Basculer favori
router.put('/:id/favorite', auth, async (req, res) => {
  try {
    const order = await Order.findOne({ _id: req.params.id, user: req.user.id });
    if (!order) return res.status(404).json({ message: 'Commande introuvable' });

    const newFavState = !order.isFavorite;
    if (newFavState) {
      await Order.updateMany({ user: req.user.id }, { isFavorite: false });
    }

    order.isFavorite = newFavState;
    await order.save();
    res.json(order);
  } catch (err) {
    res.status(500).json({ message: 'Erreur lors de la mise à jour du favori' });
  }
});

module.exports = router;