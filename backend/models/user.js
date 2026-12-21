const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  firstName: { type: String, required: true },
  lastName: { type: String, required: true },
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  phone: { type: String, default: '' },
  address: { type: String, required: true },
  city: { type: String, required: true },
  state: { type: String, required: true },
  favoritePizza: { type: mongoose.Schema.Types.ObjectId, ref: 'Pizza' }
}, { timestamps: true });

module.exports = mongoose.model('User', userSchema);