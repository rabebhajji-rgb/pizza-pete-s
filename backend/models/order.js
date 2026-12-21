const mongoose = require('mongoose');

const OrderSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  pizzaType: { type: String, default: 'Personnalisée' },
  method: { type: String, enum: ['Delivery', 'CarryOut'], default: 'Delivery' },
  size: { type: String, enum: ['Small', 'Medium', 'Large'], required: true },
  crust: { type: String, required: true },
  qty: { type: Number, default: 1 },
  toppings: [{ type: String }],
  totalPrice: { type: Number, required: true },
  isFavorite: { type: Boolean, default: false }
}, { timestamps: true });

module.exports = mongoose.model('Order', OrderSchema);