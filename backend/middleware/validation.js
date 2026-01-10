import Joi from 'joi';

/**
 * Request validation middleware
 * Validates request body against Joi schema
 */
export const validate = (schema) => {
  return (req, res, next) => {
    const { error, value } = schema.validate(req.body, {
      abortEarly: false,
      stripUnknown: true,
      allowUnknown: false
    });
    
    if (error) {
      const details = error.details.map(d => ({
        field: d.path.join('.'),
        message: d.message,
        value: d.context?.value
      }));
      
      return res.status(400).json({
        error: 'Validation failed',
        message: 'Request validation failed',
        details: details
      });
    }
    
    // Replace req.body with validated and sanitized value
    req.body = value;
    next();
  };
};

/**
 * Query parameter validation middleware
 */
export const validateQuery = (schema) => {
  return (req, res, next) => {
    const { error, value } = schema.validate(req.query, {
      abortEarly: false,
      stripUnknown: true
    });
    
    if (error) {
      const details = error.details.map(d => ({
        field: d.path.join('.'),
        message: d.message
      }));
      
      return res.status(400).json({
        error: 'Query validation failed',
        details: details
      });
    }
    
    req.query = value;
    next();
  };
};

/**
 * Path parameter validation middleware
 */
export const validateParams = (schema) => {
  return (req, res, next) => {
    const { error, value } = schema.validate(req.params, {
      abortEarly: false,
      stripUnknown: true
    });
    
    if (error) {
      const details = error.details.map(d => ({
        field: d.path.join('.'),
        message: d.message
      }));
      
      return res.status(400).json({
        error: 'Parameter validation failed',
        details: details
      });
    }
    
    req.params = value;
    next();
  };
};

// Validation schemas
export const schemas = {
  // Extract endpoint
  extract: Joi.object({
    photoUrl: Joi.string().uri().required()
      .messages({
        'string.uri': 'photoUrl must be a valid URL',
        'any.required': 'photoUrl is required'
      }),
    source: Joi.string().valid('photo', 'document', 'gallery').required()
      .messages({
        'any.only': 'source must be one of: photo, document, gallery',
        'any.required': 'source is required'
      }),
    mimeType: Joi.string().required()
      .messages({
        'any.required': 'mimeType is required'
      })
  }),

  // Self-play endpoint
  selfplay: Joi.object({
    year: Joi.string().max(20).optional()
      .messages({
        'string.max': 'year must be 20 characters or less'
      }),
    title: Joi.string().max(200).optional()
      .messages({
        'string.max': 'title must be 200 characters or less'
      }),
    context: Joi.string().min(10).max(50000).required()
      .messages({
        'string.min': 'context must be at least 10 characters',
        'string.max': 'context must be 50,000 characters or less',
        'any.required': 'context is required'
      }),
    iterations: Joi.number().integer().min(1).max(10).default(3)
      .messages({
        'number.min': 'iterations must be at least 1',
        'number.max': 'iterations must be 10 or less'
      })
  }),

  // Collective reflection endpoint
  collective: Joi.object({
    reflectionTexts: Joi.array().items(Joi.string().min(1)).min(1).max(50).required()
      .messages({
        'array.min': 'At least one reflection text is required',
        'array.max': 'Maximum 50 reflections allowed',
        'any.required': 'reflectionTexts is required'
      }),
    dateRange: Joi.string().max(100).optional()
      .messages({
        'string.max': 'dateRange must be 100 characters or less'
      })
  }),

  // Transcribe endpoint
  transcribe: Joi.object({
    audioUrl: Joi.string().uri().required()
      .messages({
        'string.uri': 'audioUrl must be a valid URL',
        'any.required': 'audioUrl is required'
      })
  }),

  // Structure endpoint
  structure: Joi.object({
    transcription: Joi.string().min(1).max(100000).required()
      .messages({
        'string.min': 'transcription cannot be empty',
        'string.max': 'transcription must be 100,000 characters or less',
        'any.required': 'transcription is required'
      })
  }),

  // Learning loop endpoint
  learningLoop: Joi.object({
    clinical_text: Joi.string().min(10).max(50000).required()
      .messages({
        'string.min': 'clinical_text must be at least 10 characters',
        'string.max': 'clinical_text must be 50,000 characters or less',
        'any.required': 'clinical_text is required'
      })
  }),

  // CPD endpoint
  cpd: Joi.object({
    year: Joi.string().max(20).optional(),
    title: Joi.string().max(200).required()
      .messages({
        'string.max': 'title must be 200 characters or less',
        'any.required': 'title is required'
      }),
    summary: Joi.string().max(5000).optional()
      .messages({
        'string.max': 'summary must be 5,000 characters or less'
      }),
    hours: Joi.number().min(0).max(1000).optional()
      .messages({
        'number.min': 'hours must be 0 or greater',
        'number.max': 'hours must be 1,000 or less'
      }),
    date: Joi.string().isoDate().optional()
      .messages({
        'string.isoDate': 'date must be a valid ISO date'
      })
  }),

  // Reinforce endpoint
  reinforce: Joi.object({
    year: Joi.string().max(20).optional(),
    rid: Joi.string().required()
      .messages({
        'any.required': 'rid (reflection ID) is required'
      }),
    rating: Joi.number().min(1).max(10).required()
      .messages({
        'number.min': 'rating must be between 1 and 10',
        'number.max': 'rating must be between 1 and 10',
        'any.required': 'rating is required'
      })
  })
};
