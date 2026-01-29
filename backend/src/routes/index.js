const { Router } = require('express');

const authRoutes = require('./auth');
const signalementsRoutes = require('./signalements');
const collectesRoutes = require('./collectes');
const notificationsRoutes = require('./notifications');
const articlesRoutes = require('./articles');
const healthRoutes = require('./health');

const router = Router();

router.use('/', healthRoutes);
router.use('/api/auth', authRoutes);
router.use('/api/signalements', signalementsRoutes);
router.use('/api/collectes', collectesRoutes);
router.use('/api/notifications', notificationsRoutes);
router.use('/api/articles', articlesRoutes);

module.exports = router;
