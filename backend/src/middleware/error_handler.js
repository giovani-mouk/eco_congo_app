function errorHandler(err, req, res, next) {
  if (res.headersSent) {
    return next(err);
  }

  const status = err.statusCode || 500;
  const message = err.message || 'Erreur interne du serveur';

  return res.status(status).json({ error: message });
}

module.exports = { errorHandler };
