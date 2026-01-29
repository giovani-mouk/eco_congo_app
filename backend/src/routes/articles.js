const { Router } = require('express');
const { body, param, query, validationResult } = require('express-validator');

const { pool } = require('../config/db');
const { authenticate, requireRole } = require('../middleware/auth');

const router = Router();

router.get(
  '/',
  authenticate,
  query('categorie').optional().isString(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { categorie } = req.query;
      const values = [];
      const where = [];

      if (categorie) {
        values.push(categorie);
        where.push(`categorie = $${values.length}`);
      }

      const sql = `SELECT id, titre, contenu, categorie, image_url, auteur, date_publication, statut
                   FROM articles
                   ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
                   ORDER BY date_publication DESC
                   LIMIT 200`;

      const result = await pool.query(sql, values);
      return res.status(200).json({ articles: result.rows });
    } catch (err) {
      return next(err);
    }
  },
);

router.post(
  '/',
  authenticate,
  requireRole(['ADMINISTRATEUR']),
  body('titre').isString().isLength({ min: 2 }),
  body('contenu').isString().isLength({ min: 10 }),
  body('categorie').optional().isString(),
  body('image_url').optional().isString(),
  body('auteur').optional().isString(),
  body('statut').optional().isIn(['PUBLIE', 'BROUILLON']),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { titre, contenu, categorie, image_url, auteur, statut } = req.body;

      const created = await pool.query(
        `INSERT INTO articles (titre, contenu, categorie, image_url, auteur, statut)
         VALUES ($1, $2, $3, $4, $5, $6)
         RETURNING id, titre, contenu, categorie, image_url, auteur, date_publication, statut`,
        [
          titre,
          contenu,
          categorie || null,
          image_url || null,
          auteur || null,
          statut || 'PUBLIE',
        ],
      );

      return res.status(201).json({ article: created.rows[0] });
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
      const result = await pool.query(
        `SELECT id, titre, contenu, categorie, image_url, auteur, date_publication, statut
         FROM articles
         WHERE id = $1`,
        [id],
      );

      if (result.rowCount === 0) {
        return res.status(404).json({ error: 'Article introuvable' });
      }

      return res.status(200).json({ article: result.rows[0] });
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
  body('titre').optional().isString().isLength({ min: 2 }),
  body('contenu').optional().isString().isLength({ min: 10 }),
  body('categorie').optional().isString(),
  body('image_url').optional().isString(),
  body('auteur').optional().isString(),
  body('statut').optional().isIn(['PUBLIE', 'BROUILLON']),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { id } = req.params;
      const { titre, contenu, categorie, image_url, auteur, statut } = req.body;

      const updated = await pool.query(
        `UPDATE articles
         SET titre = COALESCE($1, titre),
             contenu = COALESCE($2, contenu),
             categorie = COALESCE($3, categorie),
             image_url = COALESCE($4, image_url),
             auteur = COALESCE($5, auteur),
             statut = COALESCE($6, statut)
         WHERE id = $7
         RETURNING id, titre, contenu, categorie, image_url, auteur, date_publication, statut`,
        [titre || null, contenu || null, categorie || null, image_url || null, auteur || null, statut || null, id],
      );

      if (updated.rowCount === 0) {
        return res.status(404).json({ error: 'Article introuvable' });
      }

      return res.status(200).json({ article: updated.rows[0] });
    } catch (err) {
      return next(err);
    }
  },
);

router.delete(
  '/:id',
  authenticate,
  requireRole(['ADMINISTRATEUR']),
  param('id').isUUID(),
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { id } = req.params;
      const deleted = await pool.query('DELETE FROM articles WHERE id = $1 RETURNING id', [id]);
      if (deleted.rowCount === 0) {
        return res.status(404).json({ error: 'Article introuvable' });
      }

      return res.status(200).json({ ok: true });
    } catch (err) {
      return next(err);
    }
  },
);

module.exports = router;
