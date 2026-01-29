const { Router } = require('express');
const { body, param, query, validationResult } = require('express-validator');

const { pool } = require('../config/db');
const { authenticate, requireRole } = require('../middleware/auth');

const router = Router();

router.get(
  '/',
  authenticate,
  query('quartier').optional().isString(),
  query('from').optional().isISO8601(),
  query('to').optional().isISO8601(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { quartier, from, to } = req.query;

      const where = [];
      const values = [];

      if (quartier) {
        values.push(quartier);
        where.push(`quartier = $${values.length}`);
      }
      if (from) {
        values.push(from);
        where.push(`date_collecte >= $${values.length}`);
      }
      if (to) {
        values.push(to);
        where.push(`date_collecte <= $${values.length}`);
      }

      const sql = `SELECT id, quartier, date_collecte, heure_collecte, statut, agent_id, date_creation, date_maj
                   FROM collectes
                   ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
                   ORDER BY date_collecte ASC
                   LIMIT 500`;

      const result = await pool.query(sql, values);
      return res.status(200).json({ collectes: result.rows });
    } catch (err) {
      return next(err);
    }
  },
);

router.post(
  '/',
  authenticate,
  requireRole(['ADMINISTRATEUR']),
  body('quartier').isString().isLength({ min: 2 }),
  body('date_collecte').isISO8601(),
  body('heure_collecte').optional().matches(/^\d{2}:\d{2}(:\d{2})?$/),
  body('statut').optional().isIn(['PLANIFIEE', 'EN_COURS', 'TERMINEE', 'ANNULEE']),
  body('agent_id').optional().isUUID(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { quartier, date_collecte, heure_collecte, statut, agent_id } = req.body;

      const created = await pool.query(
        `INSERT INTO collectes (quartier, date_collecte, heure_collecte, statut, agent_id)
         VALUES ($1, $2, $3, $4, $5)
         RETURNING id, quartier, date_collecte, heure_collecte, statut, agent_id, date_creation, date_maj`,
        [
          quartier,
          date_collecte,
          heure_collecte || null,
          statut || 'PLANIFIEE',
          agent_id || null,
        ],
      );

      return res.status(201).json({ collecte: created.rows[0] });
    } catch (err) {
      return next(err);
    }
  },
);

router.put(
  '/:id',
  authenticate,
  requireRole(['ADMINISTRATEUR']),
  param('id').isUUID(),
  body('quartier').optional().isString().isLength({ min: 2 }),
  body('date_collecte').optional().isISO8601(),
  body('heure_collecte').optional().matches(/^\d{2}:\d{2}(:\d{2})?$/),
  body('statut').optional().isIn(['PLANIFIEE', 'EN_COURS', 'TERMINEE', 'ANNULEE']),
  body('agent_id').optional().isUUID(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { id } = req.params;
      const { quartier, date_collecte, heure_collecte, statut, agent_id } = req.body;

      const updated = await pool.query(
        `UPDATE collectes
         SET quartier = COALESCE($1, quartier),
             date_collecte = COALESCE($2, date_collecte),
             heure_collecte = COALESCE($3, heure_collecte),
             statut = COALESCE($4, statut),
             agent_id = COALESCE($5, agent_id),
             date_maj = CURRENT_TIMESTAMP
         WHERE id = $6
         RETURNING id, quartier, date_collecte, heure_collecte, statut, agent_id, date_creation, date_maj`,
        [quartier || null, date_collecte || null, heure_collecte || null, statut || null, agent_id || null, id],
      );

      if (updated.rowCount === 0) {
        return res.status(404).json({ error: 'Collecte introuvable' });
      }

      return res.status(200).json({ collecte: updated.rows[0] });
    } catch (err) {
      return next(err);
    }
  },
);

module.exports = router;
