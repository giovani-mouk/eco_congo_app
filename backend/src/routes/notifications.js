const { Router } = require('express');
const { body, param, validationResult } = require('express-validator');

const { pool } = require('../config/db');
const { authenticate, requireRole } = require('../middleware/auth');

const router = Router();

router.get('/', authenticate, async (req, res, next) => {
  try {
    const result = await pool.query(
      `SELECT id, utilisateur_id, titre, message, type, lue, date_creation
       FROM notifications
       WHERE utilisateur_id = $1
       ORDER BY date_creation DESC
       LIMIT 200`,
      [req.user.id],
    );
    return res.status(200).json({ notifications: result.rows });
  } catch (err) {
    return next(err);
  }
});

router.post(
  '/',
  authenticate,
  requireRole(['ADMINISTRATEUR']),
  body('utilisateur_id').isUUID(),
  body('titre').isString().isLength({ min: 2 }),
  body('message').isString().isLength({ min: 2 }),
  body('type').optional().isString(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { utilisateur_id, titre, message, type } = req.body;

      const created = await pool.query(
        `INSERT INTO notifications (utilisateur_id, titre, message, type)
         VALUES ($1, $2, $3, $4)
         RETURNING id, utilisateur_id, titre, message, type, lue, date_creation`,
        [utilisateur_id, titre, message, type || null],
      );

      return res.status(201).json({ notification: created.rows[0] });
    } catch (err) {
      return next(err);
    }
  },
);

router.put(
  '/:id/read',
  authenticate,
  param('id').isUUID(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { id } = req.params;
      const updated = await pool.query(
        `UPDATE notifications
         SET lue = TRUE
         WHERE id = $1 AND utilisateur_id = $2
         RETURNING id, utilisateur_id, titre, message, type, lue, date_creation`,
        [id, req.user.id],
      );

      if (updated.rowCount === 0) {
        return res.status(404).json({ error: 'Notification introuvable' });
      }

      return res.status(200).json({ notification: updated.rows[0] });
    } catch (err) {
      return next(err);
    }
  },
);

module.exports = router;
