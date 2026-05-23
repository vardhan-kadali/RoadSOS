/**
 * Global Error Handler Middleware
 */
const errorHandler = (err, req, res, next) => {
  let statusCode = res.statusCode === 200 ? 500 : res.statusCode;
  let message = err.message;
  let errors = {};

  // Log error stack for developer troubleshooting
  console.error(`\x1b[31m[API Error]\x1b[0m ${err.stack || err.message}`);

  // Mongoose Bad ObjectId cast error
  if (err.name === 'CastError') {
    statusCode = 404;
    message = `Resource not found with id of ${err.value}`;
  }

  // Mongoose duplicate key error (e.g. registered email)
  if (err.code === 11000) {
    statusCode = 400;
    const keyName = Object.keys(err.keyValue)[0];
    message = `A user with this ${keyName} already exists.`;
    errors[keyName] = `${keyName.charAt(0).toUpperCase() + keyName.slice(1)} is already registered.`;
  }

  // Mongoose validation errors
  if (err.name === 'ValidationError') {
    statusCode = 400;
    message = 'Validation failed';
    Object.values(err.errors).forEach((val) => {
      errors[val.path] = val.message;
    });
  }

  res.status(statusCode).json({
    success: false,
    message,
    errors: Object.keys(errors).length > 0 ? errors : undefined,
    stack: process.env.NODE_ENV === 'production' ? null : err.stack,
  });
};

/**
 * Route Not Found Middleware (404 Handler)
 */
const notFound = (req, res, next) => {
  const error = new Error(`Not Found - ${req.originalUrl}`);
  res.status(404);
  next(error);
};

module.exports = {
  errorHandler,
  notFound,
};
