const { Router } = require('express');
const { pool } = require('../config/db');

const router = Router();

router.get('/health', async (req, res, next) => {
  try {
    await pool.query('SELECT 1');
    return res.status(200).json({ status: 'ok' });
  } catch (err) {
    return next(err);
  }
});

module.exports = router;
