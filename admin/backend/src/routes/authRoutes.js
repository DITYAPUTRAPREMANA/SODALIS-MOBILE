import express from 'express';
import jwt from 'jsonwebtoken';
import { env } from '../config/env.js';
import { authenticateAdmin } from '../middleware/auth.js';
import { recordAuditEvent } from '../services/auditLogger.js';

const router = express.Router();

/**
 * POST /api/v1/auth/login
 * Validates identifier (email or username) and password.
 */
router.post('/login', async (req, res, next) => {
  try {
    const { identifier, password } = req.body;

    if (!identifier || !password) {
      return res.status(400).json({
        success: false,
        message: 'Identifier (email/username) and password are required.',
      });
    }

    // Verify username or email
    const isIdentifierValid =
      identifier === env.admin.username || identifier === env.admin.email;
    const isPasswordValid = password === env.admin.password;

    if (!isIdentifierValid || !isPasswordValid) {
      await recordAuditEvent({
        action: 'ADMIN_LOGIN_FAILED',
        targetType: 'auth',
        targetId: identifier,
        actor: identifier,
        reason: 'Invalid credentials provided.',
      });

      return res.status(401).json({
        success: false,
        message: 'Invalid administrative credentials.',
      });
    }

    // Sign JWT token
    const tokenPayload = {
      username: env.admin.username,
      email: env.admin.email,
      role: 'admin',
    };

    const token = jwt.sign(tokenPayload, env.jwt.secret, {
      expiresIn: env.jwt.expiresIn,
    });

    await recordAuditEvent({
      action: 'ADMIN_LOGIN_SUCCESS',
      targetType: 'auth',
      targetId: env.admin.email,
      actor: env.admin.username,
      reason: 'Successful admin login.',
    });

    res.json({
      success: true,
      message: 'Admin authentication successful.',
      data: {
        token,
        admin: {
          username: env.admin.username,
          email: env.admin.email,
          role: 'admin',
          terminal: 'Sodalis Micro-Finance Underwriting Terminal',
        },
      },
    });
  } catch (error) {
    next(error);
  }
});

/**
 * GET /api/v1/auth/me
 * Return current authenticated admin session
 */
router.get('/me', authenticateAdmin, (req, res) => {
  res.json({
    success: true,
    data: {
      username: env.admin.username,
      email: env.admin.email,
      role: 'admin',
      terminal: 'Sodalis Micro-Finance Underwriting Terminal',
      authTime: req.user.iat ? new Date(req.user.iat * 1000).toISOString() : new Date().toISOString(),
    },
  });
});

export default router;

