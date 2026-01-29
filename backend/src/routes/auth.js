const { Router } = require('express');
const { body, validationResult } = require('express-validator');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const { pool } = require('../config/db');
const { authenticate } = require('../middleware/auth');

const router = Router();

function signToken(user) {
  return jwt.sign(
    { id: user.id, email: user.email, role: user.role, nom: user.nom },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '24h' },
  );
}

router.post(
  '/register',
  body('nom').isString().isLength({ min: 2 }),
  body('email').isEmail(),
  body('password').isString().isLength({ min: 8 }),
  body('telephone').optional().isString(),
  body('quartier').optional().isString(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { nom, email, password, telephone, quartier } = req.body;

      const existing = await pool.query('SELECT id FROM utilisateurs WHERE email = $1', [email]);
      if (existing.rowCount > 0) {
        return res.status(409).json({ error: 'Cet email est déjà utilisé' });
      }

      const passwordHash = await bcrypt.hash(password, 10);

      const created = await pool.query(
        `INSERT INTO utilisateurs (nom, email, telephone, password_hash, role, quartier)
         VALUES ($1, $2, $3, $4, 'CITOYEN', $5)
         RETURNING id, nom, email, telephone, role, quartier, email_verifie, date_creation`,
        [nom, email, telephone || null, passwordHash, quartier || null],
      );

      const user = created.rows[0];
      const token = signToken(user);

      return res.status(201).json({ token, utilisateur: user });
    } catch (err) {
      return next(err);
    }
  },
);

router.post(
  '/login',
  body('email').isEmail(),
  body('password').isString(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { email, password } = req.body;
      const result = await pool.query(
        'SELECT id, nom, email, telephone, role, quartier, password_hash FROM utilisateurs WHERE email = $1',
        [email],
      );

      if (result.rowCount === 0) {
        return res.status(401).json({ error: 'Email ou mot de passe incorrect' });
      }

      const user = result.rows[0];
      const ok = await bcrypt.compare(password, user.password_hash);
      if (!ok) {
        return res.status(401).json({ error: 'Email ou mot de passe incorrect' });
      }

      const token = signToken(user);
      const { password_hash, ...publicUser } = user;
      return res.status(200).json({ token, utilisateur: publicUser });
    } catch (err) {
      return next(err);
    }
  },
);

router.get('/me', authenticate, async (req, res, next) => {
  try {
    const userId = req.user.id;
    const result = await pool.query(
      'SELECT id, nom, email, telephone, role, quartier, email_verifie, date_creation FROM utilisateurs WHERE id = $1',
      [userId],
    );

    if (result.rowCount === 0) {
      return res.status(404).json({ error: 'Utilisateur introuvable' });
    }

    return res.status(200).json({ utilisateur: result.rows[0] });
  } catch (err) {
    return next(err);
  }
});

router.put(
  '/profile',
  authenticate,
  body('nom').optional().isString().isLength({ min: 2 }),
  body('telephone').optional().isString(),
  body('quartier').optional().isString(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { nom, telephone, quartier } = req.body;
      const userId = req.user.id;

      const updated = await pool.query(
        `UPDATE utilisateurs
         SET nom = COALESCE($1, nom),
             telephone = COALESCE($2, telephone),
             quartier = COALESCE($3, quartier),
             date_maj = CURRENT_TIMESTAMP
         WHERE id = $4
         RETURNING id, nom, email, telephone, role, quartier, email_verifie, date_creation`,
        [nom || null, telephone || null, quartier || null, userId],
      );

      if (updated.rowCount === 0) {
        return res.status(404).json({ error: 'Utilisateur introuvable' });
      }

      return res.status(200).json({ utilisateur: updated.rows[0] });
    } catch (err) {
      return next(err);
    }
  },
);

router.put(
  '/password',
  authenticate,
  body('currentPassword').isString().isLength({ min: 1 }),
  body('newPassword').isString().isLength({ min: 8 }),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { currentPassword, newPassword } = req.body;
      const userId = req.user.id;

      const result = await pool.query('SELECT id, password_hash FROM utilisateurs WHERE id = $1', [userId]);
      if (result.rowCount === 0) {
        return res.status(404).json({ error: 'Utilisateur introuvable' });
      }

      const user = result.rows[0];
      const ok = await bcrypt.compare(currentPassword, user.password_hash);
      if (!ok) {
        return res.status(401).json({ error: 'Mot de passe actuel incorrect' });
      }

      const passwordHash = await bcrypt.hash(newPassword, 10);
      await pool.query(
        `UPDATE utilisateurs
         SET password_hash = $1,
             date_maj = CURRENT_TIMESTAMP
         WHERE id = $2`,
        [passwordHash, userId],
      );

      return res.status(200).json({ ok: true });
    } catch (err) {
      return next(err);
    }
  },
);

module.exports = router;
