const { Router } = require('express');
const { body, param, query, validationResult } = require('express-validator');

const { pool } = require('../config/db');
const { authenticate, requireRole } = require('../middleware/auth');

const router = Router();

router.get('/stats', authenticate, async (req, res, next) => {
  try {
    const isCitizen = req.user.role === 'CITOYEN';
    const where = [];
    const values = [];
    if (isCitizen) {
      values.push(req.user.id);
      where.push(`utilisateur_id = $${values.length}`);
    }

    const sql = `SELECT priorite, statut, COUNT(*)::int AS count
                 FROM signalements
                 ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
                 GROUP BY priorite, statut`;
    const result = await pool.query(sql, values);

    return res.status(200).json({ stats: result.rows });
  } catch (err) {
    return next(err);
  }
});

router.get(
  '/',
  authenticate,
  query('statut').optional().isString(),
  query('priorite').optional().isString(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { statut, priorite } = req.query;
      const isCitizen = req.user.role === 'CITOYEN';

      const where = [];
      const values = [];

      if (isCitizen) {
        values.push(req.user.id);
        where.push(`utilisateur_id = $${values.length}`);
      }
      if (statut) {
        values.push(statut);
        where.push(`statut = $${values.length}`);
      }
      if (priorite) {
        values.push(priorite);
        where.push(`priorite = $${values.length}`);
      }

      const sql = `SELECT id, utilisateur_id, agent_id, description, photo_url, latitude, longitude, priorite, statut, date_creation, date_maj
                   FROM signalements
                   ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
                   ORDER BY date_creation DESC
                   LIMIT 200`;

      const result = await pool.query(sql, values);
      return res.status(200).json({ signalements: result.rows });
    } catch (err) {
      return next(err);
    }
  },
);

router.post(
  '/',
  authenticate,
  requireRole(['CITOYEN', 'ADMINISTRATEUR', 'AGENT']),
  body('description').isString().isLength({ min: 10 }),
  body('photo_url').optional().isString(),
  body('latitude').optional().isFloat({ min: -90, max: 90 }),
  body('longitude').optional().isFloat({ min: -180, max: 180 }),
  body('priorite').optional().isIn(['FAIBLE', 'MOYENNE', 'ELEVEE', 'URGENTE']),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { description, photo_url, latitude, longitude, priorite } = req.body;

      const created = await pool.query(
        `INSERT INTO signalements (utilisateur_id, description, photo_url, latitude, longitude, priorite)
         VALUES ($1, $2, $3, $4, $5, $6)
         RETURNING id, utilisateur_id, agent_id, description, photo_url, latitude, longitude, priorite, statut, date_creation, date_maj`,
        [
          req.user.id,
          description,
          photo_url || null,
          latitude ?? null,
          longitude ?? null,
          priorite || 'MOYENNE',
        ],
      );

      return res.status(201).json({ signalement: created.rows[0] });
    } catch (err) {
      return next(err);
    }
  },
);

router.get(
  '/:id',
  authenticate,
  param('id').isUUID(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { id } = req.params;
      const isCitizen = req.user.role === 'CITOYEN';

      const values = [id];
      let where = 'id = $1';
      if (isCitizen) {
        values.push(req.user.id);
        where += ` AND utilisateur_id = $${values.length}`;
      }

      const result = await pool.query(
        `SELECT id, utilisateur_id, agent_id, description, photo_url, latitude, longitude, priorite, statut, date_creation, date_maj
         FROM signalements
         WHERE ${where}`,
        values,
      );

      if (result.rowCount === 0) {
        return res.status(404).json({ error: 'Signalement introuvable' });
      }

      return res.status(200).json({ signalement: result.rows[0] });
    } catch (err) {
      return next(err);
    }
  },
);

router.put(
  '/:id/status',
  authenticate,
  requireRole(['AGENT', 'ADMINISTRATEUR']),
  param('id').isUUID(),
  body('statut').isIn(['EN_ATTENTE', 'EN_COURS', 'TRAITE', 'ANNULE']),
  body('agent_id').optional().isUUID(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { id } = req.params;
      const { statut, agent_id } = req.body;

      const updated = await pool.query(
        `UPDATE signalements
         SET statut = $1,
             agent_id = COALESCE($2, agent_id),
             date_maj = CURRENT_TIMESTAMP
         WHERE id = $3
         RETURNING id, utilisateur_id, agent_id, description, photo_url, latitude, longitude, priorite, statut, date_creation, date_maj`,
        [statut, agent_id || req.user.id, id],
      );

      if (updated.rowCount === 0) {
        return res.status(404).json({ error: 'Signalement introuvable' });
      }

      return res.status(200).json({ signalement: updated.rows[0] });
    } catch (err) {
      return next(err);
    }
  },
);

router.delete(
  '/:id',
  authenticate,
  param('id').isUUID(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { id } = req.params;
      const isCitizen = req.user.role === 'CITOYEN';

      const values = [id];
      let where = 'id = $1';
      if (isCitizen) {
        values.push(req.user.id);
        where += ` AND utilisateur_id = $${values.length}`;
      }

      const deleted = await pool.query(
        `DELETE FROM signalements
         WHERE ${where}
         RETURNING id`,
        values,
      );

      if (deleted.rowCount === 0) {
        return res.status(404).json({ error: 'Signalement introuvable' });
      }

      return res.status(200).json({ ok: true });
    } catch (err) {
      return next(err);
    }
  },
);

module.exports = router;
