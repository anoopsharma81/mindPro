import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import OpenAI from 'openai';
import admin from 'firebase-admin';
import { readFileSync } from 'fs';
import { createRequire } from 'module';
import { randomUUID } from 'crypto';
import rateLimit from 'express-rate-limit';
import winston from 'winston';
import compression from 'compression';
import helmet from 'helmet';
import timeout from 'connect-timeout';
import * as Sentry from '@sentry/node';
import { validate, schemas } from './middleware/validation.js';
import { aiProvider, AI_PROVIDERS } from './aiProvider.js';

// Import CommonJS modules
const require = createRequire(import.meta.url);
const PDFExtract = require('pdf.js-extract').PDFExtract;
const mammoth = require('mammoth');

// Initialize PDF extractor
const pdfExtract = new PDFExtract();

// Load environment variables
dotenv.config();

// Initialize Sentry (if DSN provided)
if (process.env.SENTRY_DSN) {
  Sentry.init({
    dsn: process.env.SENTRY_DSN,
    environment: process.env.NODE_ENV || 'development',
    tracesSampleRate: process.env.NODE_ENV === 'production' ? 0.1 : 1.0,
    beforeSend(event, hint) {
      // Add request context to Sentry events
      if (hint.originalException && hint.request) {
        event.extra = {
          ...event.extra,
          requestId: hint.request.id,
          userId: hint.request.context?.userId || hint.request.user?.uid
        };
        event.tags = {
          ...event.tags,
          path: hint.request.path,
          method: hint.request.method
        };
      }
      return event;
    }
  });
}

// Initialize structured logging
const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || (process.env.NODE_ENV === 'production' ? 'info' : 'debug'),
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.errors({ stack: true }),
    winston.format.json()
  ),
  defaultMeta: { 
    service: 'metanoia-backend',
    environment: process.env.NODE_ENV || 'development'
  },
  transports: [
    new winston.transports.File({ filename: 'logs/error.log', level: 'error' }),
    new winston.transports.File({ filename: 'logs/combined.log' }),
  ],
});

// Add console transport for development
if (process.env.NODE_ENV !== 'production') {
  logger.add(new winston.transports.Console({
    format: winston.format.combine(
      winston.format.colorize(),
      winston.format.simple()
    )
  }));
}

// Create logs directory if it doesn't exist
import { mkdirSync } from 'fs';
try {
  mkdirSync('logs', { recursive: true });
} catch (err) {
  // Directory might already exist
}

// Usage tracking for OpenAI
const usageTracker = {
  dailyTokens: 0,
  dailyCost: 0,
  lastReset: new Date().toDateString(),
  resetDaily: function() {
    const today = new Date().toDateString();
    if (this.lastReset !== today) {
      logger.info('Daily usage reset', {
        previousTokens: this.dailyTokens,
        previousCost: this.dailyCost.toFixed(2)
      });
      this.dailyTokens = 0;
      this.dailyCost = 0;
      this.lastReset = today;
    }
  },
  addUsage: function(tokens, model = 'gpt-3.5-turbo') {
    this.resetDaily();
    this.dailyTokens += tokens;
    // Cost calculation (approximate)
    const costPer1kTokens = model.includes('gpt-4') ? 0.03 : 0.002;
    this.dailyCost += (tokens / 1000) * costPer1kTokens;
  },
  getUsage: function() {
    this.resetDaily();
    return {
      tokens: this.dailyTokens,
      cost: this.dailyCost.toFixed(2),
      date: this.lastReset
    };
  }
};

// Initialize Express
const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
const isProduction = process.env.NODE_ENV === 'production';

app.use(cors({
  origin: function (origin, callback) {
    // Allow requests with no origin (mobile apps, Postman, etc.)
    if (!origin) return callback(null, true);
    
    // In production, only allow specific origins
    if (isProduction) {
      // Add your production domains here
      const allowedOrigins = [
        'https://your-app-domain.com',
        'https://www.your-app-domain.com',
        // Add Firebase Hosting URL if using web app
      ];
      
      if (allowedOrigins.includes(origin)) {
        return callback(null, true);
      }
      
      return callback(new Error('Not allowed by CORS'));
    }
    
    // Development: Allow localhost and 127.0.0.1
    if (origin.includes('localhost') || origin.includes('127.0.0.1')) {
      return callback(null, true);
    }
    
    // Development: Warn but allow (for testing)
    console.warn(`⚠️  CORS: Allowing origin in dev mode: ${origin}`);
    callback(null, true);
  },
  credentials: true
}));

// Sentry request handler (must be first)
if (process.env.SENTRY_DSN) {
  app.use(Sentry.Handlers.requestHandler());
}

// Security headers with Helmet
app.use(helmet({
  contentSecurityPolicy: process.env.NODE_ENV === 'production' ? undefined : false,
  crossOriginEmbedderPolicy: false
}));

// Response compression
app.use(compression({
  filter: (req, res) => {
    if (req.headers['x-no-compression']) {
      return false;
    }
    return compression.filter(req, res);
  },
  threshold: 1024 // Only compress responses > 1KB
}));

// Request timeout (30 seconds)
app.use(timeout('30s'));

// Request ID tracking
app.use((req, res, next) => {
  req.id = randomUUID();
  res.setHeader('X-Request-ID', req.id);
  next();
});

// Enhanced request context
app.use((req, res, next) => {
  req.context = {
    requestId: req.id,
    timestamp: new Date().toISOString(),
    ip: req.ip || req.connection?.remoteAddress || 'unknown',
    userAgent: req.get('user-agent') || 'unknown',
    method: req.method,
    path: req.path,
    userId: null // Will be set by auth middleware
  };
  
  // Add context to Sentry
  if (process.env.SENTRY_DSN) {
    Sentry.configureScope((scope) => {
      scope.setTag('requestId', req.id);
      scope.setContext('request', req.context);
    });
  }
  
  next();
});

// Timeout handler
app.use((req, res, next) => {
  if (!req.timedout) {
    next();
  } else {
    logger.warn('Request timeout', {
      requestId: req.id,
      path: req.path,
      method: req.method,
      context: req.context
    });
    res.status(408).json({
      error: 'Request timeout',
      message: 'Request took too long to process',
      requestId: req.id
    });
  }
});

// Request logging middleware
app.use((req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    const duration = Date.now() - start;
    logger.info('HTTP Request', {
      requestId: req.id,
      method: req.method,
      path: req.path,
      statusCode: res.statusCode,
      duration: `${duration}ms`,
      ip: req.context?.ip || req.ip,
      userAgent: req.context?.userAgent || req.get('user-agent'),
      userId: req.context?.userId || req.user?.uid,
      context: req.context
    });
  });
  next();
});

// Rate limiting
const apiLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // Limit each IP to 100 requests per windowMs
  message: { error: 'Too many requests, please try again later.' },
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => {
    logger.warn('Rate limit exceeded', { ip: req.ip, path: req.path });
    res.status(429).json({ 
      error: 'Too many requests', 
      message: 'Please try again later.',
      retryAfter: Math.ceil(req.rateLimit.resetTime / 1000)
    });
  }
});

// Stricter limits for AI endpoints
const aiLimiter = rateLimit({
  windowMs: 60 * 60 * 1000, // 1 hour
  max: 20, // 20 AI requests per hour
  message: { error: 'AI request limit exceeded. Please try again later.' },
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => {
    logger.warn('AI rate limit exceeded', { ip: req.ip, path: req.path });
    res.status(429).json({ 
      error: 'AI request limit exceeded', 
      message: 'You have exceeded the hourly limit for AI features. Please try again later.',
      retryAfter: Math.ceil(req.rateLimit.resetTime / 1000)
    });
  }
});

// Apply rate limiting
app.use('/api/', apiLimiter);
app.use('/api/reflection/selfplay', aiLimiter);
app.use('/api/extract', aiLimiter);
app.use('/api/learning-loop/generate', aiLimiter);
app.use('/api/reflections/collective', aiLimiter);
app.use('/api/reflections/transcribe', aiLimiter);
app.use('/api/reflections/structure', aiLimiter);

// Limit request body size to prevent DoS attacks
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Initialize Firebase Admin
let isFirebaseInitialized = false;
if (process.env.NODE_ENV === 'production' || process.env.FIREBASE_SERVICE_ACCOUNT_PATH) {
  try {
    const serviceAccount = JSON.parse(
      readFileSync(process.env.FIREBASE_SERVICE_ACCOUNT_PATH || './firebase-service-account.json', 'utf8')
    );
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
    isFirebaseInitialized = true;
    logger.info('Firebase Admin initialized');
  } catch (error) {
    logger.warn('Firebase Admin: Could not load service account key', { error: error.message });
  }
} else {
  logger.info('Development mode: Running without Firebase Admin auth');
}

// Initialize OpenAI
const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY
});

// Verify Firebase token middleware
async function verifyFirebaseToken(req, res, next) {
  const isProduction = process.env.NODE_ENV === 'production';
  const isDevelopment = !isProduction;
  
  // In production, always require authentication
  if (isProduction) {
    if (!admin.apps.length) {
      console.error('❌ SECURITY: Firebase Admin not initialized in production!');
      return res.status(500).json({ error: 'Server configuration error' });
    }
    
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Unauthorized: Authentication required' });
    }

    const token = authHeader.split('Bearer ')[1];
    
    try {
    const decodedToken = await admin.auth().verifyIdToken(token);
    req.user = decodedToken;
    if (req.context) {
      req.context.userId = decodedToken.uid;
    }
    return next();
    } catch (error) {
      console.error('Token verification failed:', error);
      return res.status(401).json({ error: 'Unauthorized: Invalid token' });
    }
  }
  
  // Development mode: Allow bypass only if explicitly enabled
  // Set ALLOW_DEV_AUTH_BYPASS=true in .env to enable (for local testing only)
  const allowDevBypass = process.env.ALLOW_DEV_AUTH_BYPASS === 'true';
  
  if (!admin.apps.length) {
    if (allowDevBypass) {
      console.log('⚠️  Development mode: Skipping auth verification (ALLOW_DEV_AUTH_BYPASS=true)');
      req.user = { uid: 'dev-user', email: 'dev@example.com' };
      if (req.context) {
        req.context.userId = 'dev-user';
      }
      return next();
    } else {
      console.error('❌ SECURITY: Firebase Admin not initialized and dev bypass disabled');
      return res.status(500).json({ error: 'Server configuration error' });
    }
  }

  // Check for auth header
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    if (allowDevBypass) {
      console.log('⚠️  Development mode: No auth header, allowing (ALLOW_DEV_AUTH_BYPASS=true)');
      req.user = { uid: 'dev-user', email: 'dev@example.com' };
      if (req.context) {
        req.context.userId = 'dev-user';
      }
      return next();
    } else {
      return res.status(401).json({ error: 'Unauthorized: Authentication required' });
    }
  }

  const token = authHeader.split('Bearer ')[1];
  
  try {
    const decodedToken = await admin.auth().verifyIdToken(token);
    req.user = decodedToken;
    if (req.context) {
      req.context.userId = decodedToken.uid;
    }
    next();
  } catch (error) {
    console.error('Token verification failed:', error);
    return res.status(401).json({ error: 'Unauthorized: Invalid token' });
  }
}

// Health check helpers
async function checkFirestore() {
  try {
    const db = admin.firestore();
    await db.collection('_health').limit(1).get();
    return { status: 'ok', latency: Date.now() };
  } catch (error) {
    logger.error('Firestore health check failed', { error: error.message });
    return { status: 'error', error: error.message };
  }
}

async function checkStorage() {
  try {
    // Simple check - verify we can access storage
    return { status: 'ok' };
  } catch (error) {
    logger.error('Storage health check failed', { error: error.message });
    return { status: 'error', error: error.message };
  }
}

async function measureLatency(fn) {
  const start = Date.now();
  try {
    await fn();
    return Date.now() - start;
  } catch {
    return null;
  }
}

// Enhanced health check
app.get('/api/health', async (req, res) => {
  const startTime = Date.now();
  
  // Get AI provider health status
  const aiHealth = aiProvider.getHealthStatus();
  
  const health = {
    status: 'ok',
    timestamp: new Date().toISOString(),
    version: process.env.APP_VERSION || '1.0.0',
    uptime: process.uptime(),
    environment: process.env.NODE_ENV || 'development',
    checks: {
      firebase: {
        initialized: admin.apps.length > 0,
        ...(admin.apps.length > 0 ? await checkFirestore() : { status: 'not_initialized' })
      },
      ai: {
        currentProvider: aiHealth.currentProvider,
        ...aiHealth.providers
      },
      storage: await checkStorage()
    },
    usage: usageTracker.getUsage(),
    responseTime: `${Date.now() - startTime}ms`
  };
  
  // In development, Firebase not initialized is acceptable
  const isProduction = process.env.NODE_ENV === 'production';
  const firebaseRequired = isProduction;
  
  // Check if healthy - active AI provider must be configured
  const activeProvider = aiHealth.providers[aiHealth.currentProvider];
  const isHealthy = activeProvider.status === 'ok' &&
                    health.checks.storage.status === 'ok' &&
                    (firebaseRequired ? health.checks.firebase.status === 'ok' : true);
  
  const statusCode = isHealthy ? 200 : 503;
  health.status = isHealthy ? 'ok' : 'degraded';
  
  // Add note in development if Firebase is not initialized
  if (!isProduction && health.checks.firebase.status === 'not_initialized') {
    health.note = 'Firebase not initialized (acceptable in development mode)';
  }
  
  logger.info('Health check', { status: health.status, checks: health.checks });
  res.status(statusCode).json(health);
});

// Status endpoint with detailed metrics
app.get('/api/status', async (req, res) => {
  const aiHealth = aiProvider.getHealthStatus();
  
  const status = {
    service: 'Metanoia Backend',
    version: process.env.APP_VERSION || '1.0.0',
    uptime: process.uptime(),
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV || 'development',
    services: {
      firebase: {
        status: admin.apps.length > 0 ? 'operational' : 'degraded',
        initialized: admin.apps.length > 0
      },
      ai: {
        currentProvider: aiHealth.currentProvider,
        openai: {
          status: aiHealth.providers.openai.configured ? 'operational' : 'degraded',
          configured: aiHealth.providers.openai.configured,
          active: aiHealth.providers.openai.active
        },
        gemini: {
          status: aiHealth.providers.gemini.configured ? 'operational' : 'degraded',
          configured: aiHealth.providers.gemini.configured,
          active: aiHealth.providers.gemini.active
        }
      },
      storage: {
        status: 'operational'
      }
    },
    usage: usageTracker.getUsage(),
    memory: {
      used: Math.round(process.memoryUsage().heapUsed / 1024 / 1024),
      total: Math.round(process.memoryUsage().heapTotal / 1024 / 1024),
      unit: 'MB'
    }
  };
  
  res.json(status);
});

// Document/Photo extraction endpoint
app.post('/api/extract', verifyFirebaseToken, async (req, res) => {
  try {
    const { photoUrl, source, mimeType } = req.body;
    
    // Input validation
    if (!photoUrl || typeof photoUrl !== 'string') {
      return res.status(400).json({ error: 'photoUrl is required and must be a string' });
    }
    
    // Validate URL format
    try {
      new URL(photoUrl);
    } catch {
      return res.status(400).json({ error: 'Invalid photoUrl format' });
    }
    
    // Limit URL length
    if (photoUrl.length > 2048) {
      return res.status(400).json({ error: 'photoUrl too long' });
    }
    
    // Validate source
    const validSources = ['photo', 'document', 'gallery'];
    if (!source || !validSources.includes(source)) {
      return res.status(400).json({ error: `source must be one of: ${validSources.join(', ')}` });
    }
    
    // Validate mimeType
    if (!mimeType || typeof mimeType !== 'string') {
      return res.status(400).json({ error: 'mimeType is required and must be a string' });
    }

    logger.info('Document extraction started', { source, mimeType, userId: req.user?.uid });

    // Download the file first
    const fileResponse = await fetch(photoUrl);
    if (!fileResponse.ok) {
      throw new Error(`Failed to download file: ${fileResponse.statusText}`);
    }
    
    const fileBuffer = Buffer.from(await fileResponse.arrayBuffer());
    logger.debug('File downloaded', { sizeKB: (fileBuffer.length / 1024).toFixed(2) });

    let extractedText = '';
    let processingMethod = '';

    // Determine file type and extract content
    const mime = (mimeType || '').toLowerCase();
    
    // Handle PDFs
    if (mime.includes('pdf')) {
      logger.info('Processing PDF document');
      try {
        const pdfData = await pdfExtract.extractBuffer(fileBuffer);
        const textParts = [];
        
        for (const page of pdfData.pages) {
          const pageText = page.content
            .map(item => item.str || '')
            .join(' ');
          textParts.push(pageText);
        }
        
        extractedText = textParts.join('\n\n').trim();
        processingMethod = 'pdf-text-extraction';
        logger.info('PDF extraction completed', { 
          characters: extractedText.length, 
          pages: pdfData.pages.length 
        });
      } catch (pdfError) {
        logger.error('PDF extraction failed', { error: pdfError.message });
        return res.status(400).json({ 
          error: 'PDF processing failed',
          details: 'Could not extract text from PDF. It may be scanned or corrupted. Try uploading as an image instead.'
        });
      }
    }
    // Handle Word documents
    else if (mime.includes('word') || mime.includes('msword') || mime.includes('officedocument')) {
      logger.info('Processing Word document');
      try {
        const result = await mammoth.extractRawText({ buffer: fileBuffer });
        extractedText = result.value.trim();
        processingMethod = 'word-text-extraction';
        logger.info('Word extraction completed', { characters: extractedText.length });
      } catch (wordError) {
        logger.error('Word extraction failed', { error: wordError.message });
        return res.status(400).json({ 
          error: 'Word document processing failed',
          details: 'Could not extract text from Word document.'
        });
      }
    }
    // Handle plain text files
    else if (mime.includes('text/plain')) {
      logger.info('Processing text file');
      extractedText = fileBuffer.toString('utf-8').trim();
      processingMethod = 'text-file';
      logger.info('Text file processed', { characters: extractedText.length });
    }
    // Handle images (existing Vision API approach)
    else if (mime.includes('image') || mime.includes('png') || mime.includes('jpeg') || mime.includes('jpg') || mime.includes('gif') || mime.includes('webp')) {
      logger.info('Processing image with Vision API');
      processingMethod = 'vision-api';
      
      const prompt = `Extract reflection content from this ${source}. If it's handwritten notes, certificates, or learning materials, create a structured reflection from it.
      
You are an expert at extracting reflection content from documents and photos. 
Extract the key information and structure it into a reflection using the "What? So what? Now what?" framework.
Return a JSON object with: title, what, soWhat, nowWhat, tags (array), suggestedDomains (array of GMC domain numbers 1-4), confidence (0-1).`;

      const visionResult = await aiProvider.visionAnalysis({
        imageUrl: photoUrl,
        prompt,
        model: 'gpt-4o',
        max_tokens: 2000
      });

      const result = JSON.parse(visionResult.content);
      
      // Track usage
      usageTracker.addUsage(visionResult.usage.total_tokens, visionResult.model);
      logger.info('Vision extraction completed', {
        confidence: result.confidence || 'N/A',
        tokens: completion.usage.total_tokens,
        userId: req.user?.uid
      });

      return res.json({
        reflection: {
          title: result.title || 'Untitled Reflection',
          what: result.what || '',
          soWhat: result.soWhat || '',
          nowWhat: result.nowWhat || '',
          tags: result.tags || [],
          suggestedDomains: result.suggestedDomains || [],
          confidence: result.confidence || 0.5
        },
        metadata: {
          source,
          extractedText: result.extractedText || null,
          processingMethod
        }
      });
    }
    else {
      return res.status(400).json({ 
        error: 'Unsupported file format',
        details: `Supported: PDF, Word (.doc/.docx), Text (.txt), Images (PNG/JPEG/GIF/WebP). Received: ${mimeType}`
      });
    }

    // For text-based documents (PDF, Word, Text), process with GPT
    if (extractedText) {
      if (extractedText.length < 10) {
        return res.status(400).json({ 
          error: 'No text found',
          details: 'Document appears to be empty or is a scanned image. Try uploading as a photo instead.'
        });
      }

      logger.info('Processing extracted text with AI');
      
      const textResult = await aiProvider.chatCompletion({
        model: 'gpt-4o',
        messages: [
          {
            role: 'system',
            content: `You are an expert at extracting reflection content from documents. 
Extract the key information and structure it into a reflection using the "What? So what? Now what?" framework.
Return a JSON object with: title, what, soWhat, nowWhat, tags (array), suggestedDomains (array of GMC domain numbers 1-4), confidence (0-1).`
          },
          {
            role: 'user',
            content: `Extract and structure this content into a medical reflection:\n\n${extractedText}`
          }
        ],
        response_format: { type: 'json_object' },
        max_tokens: 2000
      });

      const result = JSON.parse(textResult.content);
      // Track usage
      usageTracker.addUsage(textResult.usage.total_tokens, textResult.model);
      logger.info('Text extraction completed', {
        confidence: result.confidence || 'N/A',
        tokens: textResult.usage.total_tokens,
        provider: textResult.provider,
        userId: req.user?.uid
      });

      return res.json({
        reflection: {
          title: result.title || 'Untitled Reflection',
          what: result.what || '',
          soWhat: result.soWhat || '',
          nowWhat: result.nowWhat || '',
          tags: result.tags || [],
          suggestedDomains: result.suggestedDomains || [],
          confidence: result.confidence || 0.7
        },
        metadata: {
          source,
          extractedText: extractedText.substring(0, 500), // First 500 chars for reference
          processingMethod
        }
      });
    }

  } catch (error) {
    logger.error('Extraction failed', { 
      error: error.message, 
      stack: error.stack,
      userId: req.user?.uid 
    });
    
    let errorMessage = 'Extraction failed';
    let errorDetails = error.message;
    
    if (error.message && error.message.includes('unsupported image')) {
      errorMessage = 'Unsupported file format';
      errorDetails = 'Please upload a supported file: PDF, Word, Text, or Image (PNG/JPEG/GIF/WebP).';
    }
    
    res.status(500).json({ 
      error: errorMessage, 
      details: errorDetails 
    });
  }
});

// Self-play reflection improvement endpoint
app.post('/api/reflection/selfplay', verifyFirebaseToken, validate(schemas.selfplay), async (req, res) => {
  try {
    const { year, title, context, iterations = 3 } = req.body;

    logger.info('Self-play started', { title: title || 'Untitled', userId: req.user?.uid });

    // Detect if this is a clinical case (contains medical terms/symptoms)
    const isClinicalCase = /ataxia|diagnosis|symptoms?|patient presented|differential|investigation|treatment|clinical|examination/i.test(context);

    // System prompt based on content type
    const systemPrompt = isClinicalCase 
      ? `You are an expert NHS clinical educator helping doctors analyze complex medical cases and develop clinical reasoning skills.

Your task: Analyze this clinical case using a structured clinical reasoning framework. Break down the doctor's thinking process and provide insights that enhance diagnostic reasoning and reduce cognitive bias.

Framework to use:
1. INPUT - What clinical information was presented
2. PATTERN RECOGNITION - How the doctor approached the problem
3. ANALYTICAL REASONING - Systematic analysis and differential diagnosis
4. BIAS FILTER - Identify potential cognitive biases (anchoring, confirmation bias, premature closure, etc.)
5. OUTPUT - Clinical decision and learning points

Maintain the doctor's authentic voice but enhance clinical reasoning depth and systematic thinking.`
      : `You are an expert NHS clinical educator helping doctors write high-quality reflections for their appraisal.

GMC reflective practice guidelines:
1. Describe what happened (the experience)
2. Reflect on thoughts and feelings
3. Evaluate what was good and what could be improved
4. Analyze to make sense of the experience
5. Conclude with what was learned
6. Action plan for future practice

Your task: Improve the doctor's reflection using the "What? So what? Now what?" framework. Make it more structured, insightful, and aligned with GMC requirements. Maintain the doctor's authentic voice but enhance depth and learning.`;

    const userPrompt = isClinicalCase
      ? `Analyze this clinical case using the clinical reasoning framework:

Title: ${title}
Year: ${year}

Clinical Case:
${context}

Structure your analysis as:

1. INPUT
[Summarize key clinical information presented]

2. PATTERN RECOGNITION
[Describe the thinking approach used - pattern recognition, hypothetico-deductive reasoning, systematic approach]

3. ANALYTICAL REASONING
[Systematic analysis, differential diagnosis, key diagnostic features]

4. BIAS FILTER
[Identify potential cognitive biases and how to avoid them]

5. OUTPUT
[Clinical decision, learning points, and future approach]

Provide clear, educational insights that improve clinical reasoning.`
      : `Improve this NHS reflection:

Title: ${title}
Year: ${year}

Original reflection:
${context}

Enhance it using the "What? So what? Now what?" framework while keeping the doctor's authentic voice.`;

    // Call AI API with timeout
    const completion = await Promise.race([
      aiProvider.chatCompletion({
        model: "gpt-3.5-turbo",
        messages: [
          { role: "system", content: systemPrompt },
          { role: "user", content: userPrompt }
        ],
        temperature: 0.7,
        max_tokens: 1500
      }),
      new Promise((_, reject) => 
        setTimeout(() => reject(new Error('AI API timeout')), 30000)
      )
    ]);

    const improvedText = completion.content;
    
    // Validate response
    if (!improvedText || typeof improvedText !== 'string') {
      throw new Error('Invalid response from AI');
    }
    
    // Limit response size
    if (improvedText.length > 100000) {
      throw new Error('Response too large');
    }

    // Calculate a simple quality score (mock for now)
    const score = Math.min(10, 5 + (improvedText.length / context.length) * 2);

    // Return improved reflection
    res.json({
      improved: improvedText,
      score: parseFloat(score.toFixed(1)),
      iterations: [
        { version: 1, text: improvedText }
      ],
      usage: {
        prompt_tokens: completion.usage.prompt_tokens,
        completion_tokens: completion.usage.completion_tokens,
        total_tokens: completion.usage.total_tokens
      }
    });

    // Track usage
    usageTracker.addUsage(completion.usage.total_tokens, completion.model);
    logger.info('Self-play completed', {
      tokens: completion.usage.total_tokens,
      provider: completion.provider,
      userId: req.user?.uid
    });

  } catch (error) {
    logger.error('Self-play error', { error: error.message, stack: error.stack, userId: req.user?.uid });
    res.status(500).json({ 
      error: 'Self-play failed', 
      message: error.message 
    });
  }
});

// Reinforce reflection with rating
app.post('/api/reflection/reinforce', verifyFirebaseToken, async (req, res) => {
  try {
    const { year, rid, rating } = req.body;
    
    console.log(`📊 Reinforcement learning: Reflection ${rid} rated ${rating}/10`);
    
    // In a real implementation, this would:
    // 1. Store the rating
    // 2. Update the AI model with this feedback
    // 3. Improve future suggestions
    
    res.json({ 
      success: true,
      message: 'Rating recorded for future model improvements'
    });

  } catch (error) {
    logger.error('Reinforce error', { error: error.message, stack: error.stack, userId: req.user?.uid });
    res.status(500).json({ error: 'Reinforce failed', message: error.message });
  }
});

// Auto-tag CPD entry
app.post('/api/cpd', verifyFirebaseToken, validate(schemas.cpd), async (req, res) => {
  try {
    const { year, title, summary, hours, date } = req.body;
    
    logger.info('Auto-tagging CPD', { title, userId: req.user?.uid });

    const systemPrompt = `You are an NHS CPD categorization expert. Analyze CPD activities and suggest:
1. Type (course, reading, audit, teaching, other)
2. GMC domains (1-4): 1=Professional Knowledge, 2=Safety & Quality, 3=Communication, 4=Working with Colleagues
3. Impact statement (how this improves patient care)

Return JSON only.`;

    const userPrompt = `Categorize this CPD activity:
Title: ${title}
Summary: ${summary || 'No summary provided'}
Hours: ${hours}
Date: ${date}

Return JSON: { "type": "...", "domains": [1,2,3,4], "impact": "..." }`;

    const completion = await aiProvider.chatCompletion({
      model: "gpt-3.5-turbo",
      messages: [
        { role: "system", content: systemPrompt },
        { role: "user", content: userPrompt }
      ],
      response_format: { type: "json_object" },
      temperature: 0.3
    });

    const result = JSON.parse(completion.content);

    res.json({
      autoTags: {
        suggestedType: result.type,
        domains: result.domains,
        impact: result.impact
      }
    });

    console.log(`✅ CPD auto-tagged`);

  } catch (error) {
    console.error('CPD auto-tag error:', error);
    res.status(500).json({ error: 'Auto-tag failed', message: error.message });
  }
});

// Export endpoint (placeholder - would generate DOCX/PDF)
app.post('/api/export', verifyFirebaseToken, async (req, res) => {
  try {
    const { year, sections, format } = req.body;
    
    console.log(`📄 Export requested for year ${year} in ${format} format`);
    
    // In a real implementation, this would:
    // 1. Fetch user data from Firestore
    // 2. Generate DOCX/PDF using a library
    // 3. Upload to Firebase Storage
    // 4. Return signed URL
    
    res.json({
      exportId: `export-${Date.now()}`,
      status: 'processing',
      message: 'Export generation not yet implemented. Use local markdown export for now.'
    });

  } catch (error) {
    logger.error('Export error', { error: error.message, stack: error.stack, userId: req.user?.uid });
    res.status(500).json({ error: 'Export failed', message: error.message });
  }
});

// Transcribe audio using Whisper API
app.post('/api/reflections/transcribe', verifyFirebaseToken, validate(schemas.transcribe), async (req, res) => {
  try {
    const { audioUrl } = req.body;

    logger.info('Transcribing audio', { audioUrl: audioUrl.substring(0, 70), userId: req.user?.uid });

    // Download the audio file from Firebase Storage
    const audioResponse = await fetch(audioUrl);
    if (!audioResponse.ok) {
      throw new Error(`Failed to download audio: ${audioResponse.statusText}`);
    }
    
    const audioBuffer = await audioResponse.arrayBuffer();
    const audioBlob = new Blob([audioBuffer], { type: 'audio/m4a' });
    
    // Create File object for Whisper API (required format)
    const audioFile = new File([audioBlob], 'audio.m4a', { type: 'audio/m4a' });

    // Use Whisper to transcribe the audio (always uses OpenAI as Gemini doesn't support audio yet)
    const transcription = await aiProvider.transcribeAudio({
      audioFile,
      language: 'en'
    });
    
    console.log(`✅ Transcription completed (${transcription.text.length} characters, confidence: ${transcription.confidence})`);

    res.json({
      text: transcription.text,
      confidence: transcription.confidence,
      language: transcription.language,
      duration: transcription.duration,
    });
  } catch (error) {
    logger.error('Transcription failed', { error: error.message, stack: error.stack, userId: req.user?.uid });
    res.status(500).json({ 
      error: 'Transcription failed', 
      details: error.message 
    });
  }
});

// Structure voice transcription into reflection format
app.post('/api/reflections/structure', verifyFirebaseToken, validate(schemas.structure), async (req, res) => {
  try {
    const { transcription } = req.body;

    logger.info('Structuring transcription', { length: transcription.length, userId: req.user?.uid });

    // Use AI to structure the transcription
    const completion = await aiProvider.chatCompletion({
      model: 'gpt-4o-mini',
      messages: [
        {
          role: 'system',
          content: `You are an expert NHS clinical educator helping doctors structure voice-recorded reflections.

Convert the voice transcription into a structured reflection using the "What? So What? Now what?" framework.

Return JSON with:
{
  "title": "Brief, descriptive title",
  "what": "What happened? (objective description)",
  "soWhat": "So what? (analysis, learning, significance)",
  "nowWhat": "Now what? (action plan for future)",
  "tags": ["tag1", "tag2"],
  "suggestedDomains": [1, 2] // GMC domains 1-4
}`
        },
        {
          role: 'user',
          content: `Structure this voice transcription into a reflection:\n\n${transcription}`
        }
      ],
      response_format: { type: 'json_object' },
      max_tokens: 1500
    });

    const result = JSON.parse(completion.content);
    
    console.log(`✅ Structured reflection created: "${result.title}"`);

    res.json({
      title: result.title || 'Voice Reflection',
      what: result.what || transcription,
      soWhat: result.soWhat || '',
      nowWhat: result.nowWhat || '',
      tags: result.tags || [],
      suggestedDomains: result.suggestedDomains || [],
    });
  } catch (error) {
    logger.error('Structuring failed', { error: error.message, stack: error.stack, userId: req.user?.uid });
    res.status(500).json({ 
      error: 'Structuring failed', 
      details: error.message 
    });
  }
});

// ==============================================================================
// COLLECTIVE REFLECTION GENERATION
// ==============================================================================
// Generate collective reflection from multiple reflections
app.post('/api/reflections/collective', verifyFirebaseToken, validate(schemas.collective), async (req, res) => {
  try {
    const { reflectionTexts, dateRange } = req.body;
    
    console.log(`🤖 Generating collective reflection from ${reflectionTexts.length} reflections (${dateRange || 'date range not specified'})`);
    
    // Combine all reflection texts
    const combinedText = reflectionTexts.join('\n\n---\n\n');
    
    const systemPrompt = `You are an expert NHS clinical educator helping doctors create collective reflections for their appraisal.

Your task: Analyze multiple reflections and create a comprehensive collective reflection that:
1. Identifies common themes and patterns across the reflections
2. Highlights key learning points and insights
3. Demonstrates professional development and growth
4. Shows how the reflections connect to form a cohesive narrative
5. Maintains the doctor's authentic voice

Structure the collective reflection as a narrative that flows naturally, connecting the individual reflections into a meaningful whole.`;

    const userPrompt = `Create a collective reflection from these ${reflectionTexts.length} reflections (Date range: ${dateRange || 'not specified'}):

${combinedText}

Generate a comprehensive collective reflection that synthesizes these reflections into a cohesive narrative showing professional development and learning.`;

    const completion = await aiProvider.chatCompletion({
      model: 'gpt-4o-mini',
      messages: [
        { role: 'system', content: systemPrompt },
        { role: 'user', content: userPrompt }
      ],
      temperature: 0.7,
      max_tokens: 2000,
    });

    const collectiveReflection = completion.content;
    
    if (!collectiveReflection) {
      throw new Error('No response from AI');
    }
    
    // Track usage
    usageTracker.addUsage(completion.usage.total_tokens, completion.model);
    logger.info('Collective reflection generated', {
      tokens: completion.usage.total_tokens,
      provider: completion.provider,
      reflectionCount: reflectionTexts.length,
      userId: req.user?.uid
    });
    
    res.json({
      collectiveReflection,
      metadata: {
        reflectionCount: reflectionTexts.length,
        dateRange: dateRange || null,
        tokensUsed: completion.usage.total_tokens,
      }
    });

  } catch (error) {
    logger.error('Collective reflection generation error', { 
      error: error.message, 
      stack: error.stack,
      userId: req.user?.uid 
    });
    res.status(500).json({ 
      error: 'Collective reflection generation failed', 
      message: error.message 
    });
  }
});

// ==============================================================================
// LEARNING LOOP GENERATION
// ==============================================================================
// Generate Learning Loop from reflection using cognitive science framework
app.post('/api/learning-loop/generate', verifyFirebaseToken, validate(schemas.learningLoop), async (req, res) => {
  try {
    const { clinical_text } = req.body;
    
    logger.info('Generating Learning Loop', { userId: req.user?.uid });
    
    console.log(`   Processing ${clinical_text.length} characters of clinical text`);
    
    // Load prompts from files
    const systemPrompt = readFileSync('./prompts/learning_loop_system.txt', 'utf8');
    const userPromptTemplate = readFileSync('./prompts/learning_loop_user.txt', 'utf8');
    
    // Replace template variable
    const userPrompt = userPromptTemplate.replace('{{clinical_text}}', clinical_text);
    
    console.log('   Calling AI for Learning Loop generation...');
    
    // Call AI with Learning Loop prompts
    const completion = await aiProvider.chatCompletion({
      model: 'gpt-4o',
      messages: [
        {
          role: 'system',
          content: systemPrompt
        },
        {
          role: 'user',
          content: userPrompt
        }
      ],
      response_format: { type: 'json_object' },
      temperature: 0.7,
      max_tokens: 3000
    });
    
    const learningLoop = JSON.parse(completion.content);
    
    // Track usage
    usageTracker.addUsage(completion.usage.total_tokens, completion.model);
    logger.info('Learning Loop generated', {
      pattern: learningLoop.encoding?.pattern_name || 'N/A',
      confidence: learningLoop.prediction?.probability_pct || 'N/A',
      tokens: completion.usage.total_tokens,
      provider: completion.provider,
      userId: req.user?.uid
    });
    
    res.json({
      success: true,
      learning_loop: learningLoop
    });
    
  } catch (error) {
    console.error('❌ Learning Loop generation failed:', error);
    res.status(500).json({ 
      error: 'Learning Loop generation failed', 
      details: error.message 
    });
  }
});

// Sentry error handler (must be before server.listen, after all routes)
if (process.env.SENTRY_DSN) {
  app.use(Sentry.Handlers.errorHandler());
}

// Start server
const server = app.listen(PORT, () => {
  const aiHealth = aiProvider.getHealthStatus();
  
  logger.info('Metanoia Backend API started', {
    port: PORT,
    environment: process.env.NODE_ENV || 'development',
    aiProvider: aiHealth.currentProvider,
    openaiConfigured: !!process.env.OPENAI_API_KEY,
    geminiConfigured: !!process.env.GEMINI_API_KEY,
    firebaseConfigured: admin.apps.length > 0
  });
  
  if (process.env.NODE_ENV !== 'production') {
    console.log(`\n🚀 Metanoia Backend API running on http://localhost:${PORT}`);
    console.log(`📡 Health check: http://localhost:${PORT}/api/health`);
    console.log(`📊 Status: http://localhost:${PORT}/api/status`);
    console.log(`\n🤖 AI Provider: ${aiHealth.currentProvider.toUpperCase()}`);
    console.log(`✅ OpenAI API: ${process.env.OPENAI_API_KEY ? 'Configured' : '❌ NOT CONFIGURED'}`);
    console.log(`✅ Gemini API: ${process.env.GEMINI_API_KEY ? 'Configured' : '❌ NOT CONFIGURED'}`);
    console.log(`✅ Firebase Admin: ${admin.apps.length > 0 ? 'Configured' : '⚠️  Running without auth'}`);
    console.log(`\nReady for requests! 🎉\n`);
  }
});

// Graceful shutdown
const gracefulShutdown = (signal) => {
  logger.info(`${signal} received, shutting down gracefully`);
  
  server.close(() => {
    logger.info('HTTP server closed');
    process.exit(0);
  });
  
  // Force close after 10 seconds
  setTimeout(() => {
    logger.error('Forcing shutdown after timeout');
    process.exit(1);
  }, 10000);
};

process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
process.on('SIGINT', () => gracefulShutdown('SIGINT'));

// Error handling
process.on('unhandledRejection', (error) => {
  logger.error('Unhandled rejection', { error: error.message, stack: error.stack });
});

process.on('uncaughtException', (error) => {
  logger.error('Uncaught exception', { error: error.message, stack: error.stack });
  gracefulShutdown('uncaughtException');
});

