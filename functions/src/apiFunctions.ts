import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import OpenAI from 'openai';
import { PDFExtract } from 'pdf.js-extract';
import * as mammoth from 'mammoth';

// Initialize PDF extractor
const pdfExtract = new PDFExtract();

// Lazy initialization of OpenAI to avoid errors during Firebase analysis
function getOpenAI(): OpenAI {
  let apiKey = process.env.OPENAI_API_KEY;
  if (!apiKey) {
    throw new Error('OPENAI_API_KEY environment variable not set');
  }
  // Clean the API key: remove all whitespace (including newlines), "Bearer " prefix, etc.
  apiKey = apiKey.replace(/\s+/g, '').trim(); // Remove all whitespace including newlines
  // Remove "Bearer " prefix if present (case-insensitive)
  if (apiKey.toLowerCase().startsWith('bearer')) {
    apiKey = apiKey.substring(6).trim();
  }
  // Validate API key format (should start with "sk-" and be reasonable length)
  if (!apiKey || !apiKey.startsWith('sk-') || apiKey.length < 20) {
    throw new Error(`OPENAI_API_KEY appears to be invalid. Expected format: sk-... (got ${apiKey ? `${apiKey.substring(0, 10)}...` : 'empty'})`);
  }
  return new OpenAI({ apiKey });
}

/**
 * Extract reflection from document/photo
 * POST /api/extract
 */
export const extract = functions
  .region('europe-west2')
  .runWith({
    timeoutSeconds: 540,
    memory: '512MB',
    secrets: ['OPENAI_API_KEY'],
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { photoUrl, source, mimeType } = data;
    if (!photoUrl || !source || !mimeType) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing required fields');
    }

    // Normalize MIME type
    const normalizedMimeType = (mimeType || '').toLowerCase().trim();
    
    // Check if file type is supported
    const isImageType = normalizedMimeType.startsWith('image/') && (
      normalizedMimeType.includes('jpeg') || 
      normalizedMimeType.includes('jpg') || 
      normalizedMimeType.includes('png') || 
      normalizedMimeType.includes('gif') || 
      normalizedMimeType.includes('webp') || 
      normalizedMimeType.includes('bmp') || 
      normalizedMimeType.includes('tiff') || 
      normalizedMimeType.includes('tif')
    );
    const isPdfType = normalizedMimeType.includes('pdf');
    const isWordType = normalizedMimeType.includes('word') || 
                       normalizedMimeType.includes('msword') || 
                       normalizedMimeType.includes('officedocument');
    const isTextType = normalizedMimeType.includes('text/plain');
    
    if (!isImageType && !isPdfType && !isWordType && !isTextType) {
      functions.logger.error('Unsupported MIME type', { mimeType, normalizedMimeType });
      throw new functions.https.HttpsError(
        'invalid-argument',
        `Unsupported file type: ${mimeType}. Supported types: Images (JPEG, PNG, GIF, WebP), PDF, Word (.doc/.docx), Text (.txt)`,
        { 
          receivedMimeType: mimeType,
          supportedTypes: ['image/jpeg', 'image/png', 'image/gif', 'image/webp', 'application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'text/plain']
        }
      );
    }

    try {
      functions.logger.info('Starting extraction', { source, mimeType: normalizedMimeType, photoUrl: photoUrl.substring(0, 100) });
      
      // Download file from Firebase Storage using Admin SDK (bypasses security rules)
      functions.logger.info('Downloading file from Firebase Storage using Admin SDK...');
      
      let fileBuffer: Buffer;
      try {
        // Extract the file path from the download URL
        // Firebase Storage URLs look like: https://firebasestorage.googleapis.com/v0/b/{bucket}/o/{path}?alt=media&token={token}
        const urlObj = new URL(photoUrl);
        const pathMatch = urlObj.pathname.match(/\/o\/(.+)$/);
        
        if (pathMatch) {
          // Decode the path (URL encoded)
          const filePath = decodeURIComponent(pathMatch[1].replace(/%2F/g, '/'));
          functions.logger.info('Extracted file path from URL', { filePath });
          
          // Use Admin SDK to download the file (bypasses security rules)
          const bucket = admin.storage().bucket();
          const file = bucket.file(filePath);
          
          // Check if file exists
          const [exists] = await file.exists();
          if (!exists) {
            throw new Error(`File not found at path: ${filePath}`);
          }
          
          // Download the file
          const [buffer] = await file.download();
          fileBuffer = Buffer.from(buffer);
        } else {
          // Fallback to fetch if we can't parse the URL (for backward compatibility)
          functions.logger.warn('Could not parse Storage URL, falling back to fetch', { photoUrl: photoUrl.substring(0, 100) });
          const fileResponse = await fetch(photoUrl);
          if (!fileResponse.ok) {
            const errorMsg = `Failed to download file: ${fileResponse.status} ${fileResponse.statusText}`;
            functions.logger.error('File download failed', { status: fileResponse.status, statusText: fileResponse.statusText });
            throw new Error(errorMsg);
          }
          fileBuffer = Buffer.from(await fileResponse.arrayBuffer());
        }
      } catch (downloadError: any) {
        functions.logger.error('File download failed', {
          error: downloadError.message,
          stack: downloadError.stack,
        });
        throw new Error(`Failed to download file from Storage: ${downloadError.message}`);
      }
      
      const fileSizeKB = (fileBuffer.length / 1024).toFixed(2);
      functions.logger.info('File downloaded successfully', { sizeKB: fileSizeKB });

      let extractedText = '';
      let processingMethod = '';

      // Process based on file type
      if (isPdfType) {
        // Extract text from PDF
        functions.logger.info('Processing PDF document...');
        try {
          const pdfData = await pdfExtract.extractBuffer(fileBuffer);
          const textParts: string[] = [];
          
          for (const page of pdfData.pages) {
            const pageText = page.content
              .map((item: any) => item.str || '')
              .join(' ');
            textParts.push(pageText);
          }
          
          extractedText = textParts.join('\n\n').trim();
          processingMethod = 'pdf-text-extraction';
          functions.logger.info(`Extracted ${extractedText.length} characters from ${pdfData.pages.length} pages`);
        } catch (pdfError: any) {
          functions.logger.error('PDF extraction failed', { error: pdfError.message });
          throw new Error(`PDF processing failed: Could not extract text from PDF. It may be scanned or corrupted. Try uploading as an image instead.`);
        }
      } else if (isWordType) {
        // Extract text from Word document
        functions.logger.info('Processing Word document...');
        try {
          const result = await mammoth.extractRawText({ buffer: fileBuffer });
          extractedText = result.value.trim();
          processingMethod = 'word-text-extraction';
          functions.logger.info(`Extracted ${extractedText.length} characters from Word doc`);
        } catch (wordError: any) {
          functions.logger.error('Word extraction failed', { error: wordError.message });
          throw new Error(`Word document processing failed: Could not extract text from Word document.`);
        }
      } else if (isTextType) {
        // Read text file directly
        functions.logger.info('Processing text file...');
        extractedText = fileBuffer.toString('utf-8').trim();
        processingMethod = 'text-file';
        functions.logger.info(`Read ${extractedText.length} characters from text file`);
      } else if (isImageType) {
        // Use GPT-4o Vision for images
        functions.logger.info('Processing image with GPT-4o Vision API...');
        processingMethod = 'vision-api';
        
        const base64Image = fileBuffer.toString('base64');
        
        // Normalize image MIME type
        let imageMimeType = normalizedMimeType;
        if (normalizedMimeType.includes('jpeg') || normalizedMimeType.includes('jpg')) {
          imageMimeType = 'image/jpeg';
        } else if (normalizedMimeType.includes('png')) {
          imageMimeType = 'image/png';
        } else if (normalizedMimeType.includes('gif')) {
          imageMimeType = 'image/gif';
        } else if (normalizedMimeType.includes('webp')) {
          imageMimeType = 'image/webp';
        } else if (normalizedMimeType.includes('bmp')) {
          imageMimeType = 'image/bmp';
        } else if (normalizedMimeType.includes('tiff') || normalizedMimeType.includes('tif')) {
          imageMimeType = 'image/tiff';
        }
        
        const response = await getOpenAI().chat.completions.create({
          model: 'gpt-4o',
          messages: [
            {
              role: 'system',
              content: 'You are an AI assistant that extracts structured reflection content from medical documents, certificates, and photos. Extract key information and structure it into a reflection format.',
            },
            {
              role: 'user',
              content: [
                {
                  type: 'image_url',
                  image_url: {
                    url: `data:${imageMimeType};base64,${base64Image}`,
                  },
                },
                {
                  type: 'text',
                  text: 'Extract the content from this image and structure it as a reflection with: title, what (description), soWhat (analysis), nowWhat (action plan), tags, and suggested GMC domains (1-4). Return JSON format.',
                },
              ],
            },
          ],
          max_tokens: 2000,
          response_format: { type: 'json_object' },
        });

        const content = response.choices[0]?.message?.content || '';
        functions.logger.info('OpenAI Vision response received', { contentLength: content.length });
        
        if (!content || content.trim().length === 0) {
          throw new Error('OpenAI returned empty response');
        }

        // Parse JSON response
        let extracted;
        try {
          extracted = JSON.parse(content);
        } catch (parseError: any) {
          const jsonMatch = content.match(/\{[\s\S]*\}/);
          if (!jsonMatch) {
            functions.logger.error('Failed to parse AI response', { content: content.substring(0, 200) });
            throw new Error(`Failed to parse AI response: ${parseError.message}`);
          }
          extracted = JSON.parse(jsonMatch[0]);
        }

        functions.logger.info('Image extraction successful', { 
          hasTitle: !!extracted.title,
          hasWhat: !!extracted.what,
          tagsCount: extracted.tags?.length || 0
        });

        return {
          success: true,
          reflection: {
            title: extracted.title || 'Extracted Reflection',
            what: extracted.what || '',
            soWhat: extracted.soWhat || '',
            nowWhat: extracted.nowWhat || '',
            tags: extracted.tags || [],
            suggestedDomains: extracted.suggestedDomains || [1],
            confidence: extracted.confidence || 0.8,
          },
        };
      }

      // For text-based documents (PDF, Word, Text), process extracted text with GPT-4o
      if (extractedText) {
        if (extractedText.length < 10) {
          throw new Error('No text found: Document appears to be empty or is a scanned image. Try uploading as a photo instead.');
        }

        functions.logger.info('Processing extracted text with GPT-4o...', { 
          textLength: extractedText.length,
          processingMethod 
        });
        
        const response = await getOpenAI().chat.completions.create({
          model: 'gpt-4o',
          messages: [
            {
              role: 'system',
              content: 'You are an expert at extracting reflection content from documents. Extract the key information and structure it into a reflection using the "What? So what? Now what?" framework. Return a JSON object with: title, what, soWhat, nowWhat, tags (array), suggestedDomains (array of GMC domain numbers 1-4), confidence (0-1).',
            },
            {
              role: 'user',
              content: `Extract and structure this content into a medical reflection:\n\n${extractedText.substring(0, 15000)}`, // Limit to 15k chars to avoid token limits
            },
          ],
          max_tokens: 2000,
          response_format: { type: 'json_object' },
        });

        const content = response.choices[0]?.message?.content || '';
        functions.logger.info('OpenAI text processing response received', { contentLength: content.length });
        
        if (!content || content.trim().length === 0) {
          throw new Error('OpenAI returned empty response');
        }

        // Parse JSON response
        let extracted;
        try {
          extracted = JSON.parse(content);
        } catch (parseError: any) {
          const jsonMatch = content.match(/\{[\s\S]*\}/);
          if (!jsonMatch) {
            functions.logger.error('Failed to parse AI response', { content: content.substring(0, 200) });
            throw new Error(`Failed to parse AI response: ${parseError.message}`);
          }
          extracted = JSON.parse(jsonMatch[0]);
        }

        functions.logger.info('Text extraction successful', { 
          hasTitle: !!extracted.title,
          hasWhat: !!extracted.what,
          tagsCount: extracted.tags?.length || 0,
          processingMethod
        });

        return {
          success: true,
          reflection: {
            title: extracted.title || 'Extracted Reflection',
            what: extracted.what || '',
            soWhat: extracted.soWhat || '',
            nowWhat: extracted.nowWhat || '',
            tags: extracted.tags || [],
            suggestedDomains: extracted.suggestedDomains || [1],
            confidence: extracted.confidence || 0.7,
          },
        };
      }

      // This should never be reached, but TypeScript needs it
      throw new Error('Unexpected error: No content extracted from file');
    } catch (error: any) {
      functions.logger.error('Extraction failed', {
        error: error.message,
        stack: error.stack,
        name: error.name,
        source,
        mimeType,
      });
      
      // Provide more specific error messages
      const errorMessage = error.message || 'Unknown error';
      const errorStr = errorMessage.toLowerCase();
      
      let userMessage = 'Extraction failed';
      if (errorStr.includes('openai') || errorStr.includes('api key') || errorStr.includes('authentication')) {
        userMessage = 'OpenAI API error. Please check API key configuration.';
      } else if (errorStr.includes('download') || errorStr.includes('fetch')) {
        userMessage = 'Failed to download file from storage. Please check file URL and permissions.';
      } else if (errorStr.includes('parse') || errorStr.includes('json')) {
        userMessage = 'Failed to parse AI response. The document may be too complex or unclear.';
      } else if (errorStr.includes('timeout') || errorStr.includes('deadline')) {
        userMessage = 'Extraction timed out. The file may be too large or complex.';
      } else if (errorStr.includes('quota') || errorStr.includes('rate limit')) {
        userMessage = 'OpenAI API quota exceeded. Please try again later.';
      }
      
      throw new functions.https.HttpsError(
        'internal',
        userMessage,
        { 
          details: errorMessage,
          originalError: error.name,
        }
      );
    }
  });

/**
 * Transcribe audio using Whisper
 * POST /api/reflections/transcribe
 */
export const transcribeAudio = functions
  .region('europe-west2')
  .runWith({
    timeoutSeconds: 540,
    memory: '512MB',
    secrets: ['OPENAI_API_KEY'],
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { audioUrl } = data;
    if (!audioUrl) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing audioUrl');
    }

    try {
      // Download audio from Firebase Storage
      const audioResponse = await fetch(audioUrl);
      if (!audioResponse.ok) {
        throw new Error(`Failed to download audio: ${audioResponse.statusText}`);
      }

      const audioBuffer = Buffer.from(await audioResponse.arrayBuffer());
      
      // Detect file type from URL or default to webm for web recordings
      let fileName = 'audio.m4a';
      let mimeType = 'audio/m4a';
      
      if (audioUrl.includes('.webm')) {
        fileName = 'audio.webm';
        mimeType = 'audio/webm';
      } else if (audioUrl.includes('.ogg')) {
        fileName = 'audio.ogg';
        mimeType = 'audio/ogg';
      } else if (audioUrl.includes('.mp3')) {
        fileName = 'audio.mp3';
        mimeType = 'audio/mp3';
      } else if (audioUrl.includes('.wav')) {
        fileName = 'audio.wav';
        mimeType = 'audio/wav';
      }
      
      functions.logger.info(`Transcribing ${fileName} (${mimeType}), size: ${audioBuffer.length} bytes`);
      
      // Create a File-like object for OpenAI (Node.js compatible)
      // OpenAI SDK expects a File object with name and stream
      const audioFile = new File([audioBuffer], fileName, { type: mimeType });

      // Transcribe with Whisper
      const transcription = await getOpenAI().audio.transcriptions.create({
        file: audioFile,
        model: 'whisper-1',
        language: 'en',
      });

      functions.logger.info(`Transcription completed: ${transcription.text.length} characters`);

      return {
        success: true,
        transcription: transcription.text,
        text: transcription.text, // Include both for compatibility
      };
    } catch (error: any) {
      functions.logger.error('Transcription failed', error);
      throw new functions.https.HttpsError('internal', 'Transcription failed', error.message);
    }
  });

/**
 * Structure transcription into reflection
 * POST /api/reflections/structure
 */
export const structureTranscription = functions
  .region('europe-west2')
  .runWith({
    timeoutSeconds: 300,
    memory: '512MB',
    secrets: ['OPENAI_API_KEY'],
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { transcription } = data;
    if (!transcription) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing transcription');
    }

    // Log the input to help debug issues
    functions.logger.info('structureTranscription called', {
      transcriptionLength: transcription.length,
      transcriptionPreview: transcription.substring(0, Math.min(200, transcription.length)),
      timestamp: new Date().toISOString(),
    });

    // Create a unique request ID to prevent any caching
    const requestId = `req_${Date.now()}_${Math.random().toString(36).substring(7)}`;

    try {
      const response = await getOpenAI().chat.completions.create({
        model: 'gpt-4o-mini',
        messages: [
          {
            role: 'system',
            content: 'You are an expert NHS clinical educator helping doctors structure their reflections using the "What? So What? Now What?" framework.\n\nCRITICAL INSTRUCTIONS - READ CAREFULLY:\n1. You MUST ONLY use the information provided in the user\'s input text below. DO NOT use any information from previous conversations.\n2. Do NOT invent, assume, or generate any content that is not explicitly stated or clearly implied in the input text.\n3. Do NOT use examples from previous conversations or generic medical cases.\n4. Do NOT repeat content from previous requests - each request is independent.\n5. The title MUST be based EXCLUSIVELY on the actual content of the input text provided.\n6. If the input is brief or unclear, structure it as-is without adding fictional details.\n7. Do NOT create generic reflections about common medical conditions unless the input specifically mentions them.\n8. If the input mentions specific conditions, patients, or situations, use ONLY those - do not substitute with generic examples.\n\nReturn JSON with:\n{\n  "title": "Brief, descriptive title based ONLY on the input content",\n  "what": "What happened? (objective description based ONLY on the input)",\n  "soWhat": "So what? (analysis, learning, significance derived ONLY from the input)",\n  "nowWhat": "Now what? (action plan for future based ONLY on the input)",\n  "tags": ["tag1", "tag2"],\n  "suggestedDomains": [1, 2] // GMC domains 1-4\n}',
          },
          {
            role: 'user',
            content: `[Request ID: ${requestId}]\n\nStructure ONLY the following text into a professional medical reflection. This is a NEW, INDEPENDENT request. Use ONLY the information provided here - do not add any details that are not in this text, and do not use content from any previous requests:\n\n---INPUT TEXT START---\n${transcription}\n---INPUT TEXT END---\n\nIMPORTANT: The text above is the ONLY source of information. Do not reference, repeat, or use content from any previous conversations or requests. Create a meaningful title and structure the content using the What? So What? Now What? framework. Base your response EXCLUSIVELY on the text between the markers above. Return JSON with: title, what, soWhat, nowWhat, tags (array), suggestedDomains (array of numbers 1-4).`,
          },
        ],
        response_format: { type: 'json_object' },
        max_tokens: 1500,
        temperature: 0.1, // Very low temperature to minimize creativity and stick strictly to input
      });

      const content = response.choices[0]?.message?.content || '{}';
      const structured = JSON.parse(content);

      // Log the response to help debug
      functions.logger.info('structureTranscription response', {
        title: structured.title,
        whatPreview: structured.what?.substring(0, Math.min(100, structured.what?.length || 0)),
        inputPreview: transcription.substring(0, Math.min(100, transcription.length)),
      });

      return {
        success: true,
        reflection: {
          title: structured.title || 'Voice Reflection',
          what: structured.what || transcription,
          soWhat: structured.soWhat || '',
          nowWhat: structured.nowWhat || '',
          tags: structured.tags || [],
          suggestedDomains: structured.suggestedDomains || [1],
        },
      };
    } catch (error: any) {
      functions.logger.error('Structuring failed', error);
      throw new functions.https.HttpsError('internal', 'Structuring failed', error.message);
    }
  });

/**
 * Generate title from reflection text
 * POST /api/reflection/generate-title
 */
export const generateTitle = functions
  .region('europe-west2')
  .runWith({
    timeoutSeconds: 30,
    memory: '256MB',
    secrets: ['OPENAI_API_KEY'],
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { text } = data;
    if (!text || typeof text !== 'string' || text.trim().length === 0) {
      throw new functions.https.HttpsError('invalid-argument', 'Text is required');
    }

    try {
      functions.logger.info('Generating title', { textLength: text.length });

      const completion = await getOpenAI().chat.completions.create({
        model: 'gpt-3.5-turbo',
        messages: [
          {
            role: 'system',
            content: `You are an expert at creating concise, descriptive titles for medical reflections. 
Generate a brief title (5-10 words) that captures the essence of the reflection. 
The title should be professional, specific, and suitable for an NHS doctor's appraisal portfolio.
Return ONLY the title text, nothing else.`,
          },
          {
            role: 'user',
            content: `Generate a title for this reflection:\n\n${text}`,
          },
        ],
        temperature: 0.7,
        max_tokens: 50,
      });

      const title = completion.choices[0]?.message?.content?.trim() || 'Untitled Reflection';

      functions.logger.info('Title generated', { title });

      return { title };
    } catch (error: any) {
      functions.logger.error('Title generation failed', error);
      throw new functions.https.HttpsError('internal', 'Title generation failed', error.message);
    }
  });

/**
 * Self-play reflection improvement
 * POST /api/reflection/selfplay
 */
export const selfPlay = functions
  .region('europe-west2')
  .runWith({
    timeoutSeconds: 540, // Maximum timeout (9 minutes) for Firebase Functions
    memory: '1GB', // Increased memory for better performance
    secrets: ['OPENAI_API_KEY'],
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { year, title, context: reflectionContext, iterations = 1 } = data; // Reduced default to 1 for faster response
    if (!year || !title || !reflectionContext) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing required fields');
    }

    try {
      functions.logger.info('Starting self-play', { iterations, title });
      
      // Always use clinical reasoning framework for all reflections
      const systemPrompt = `You are an expert NHS clinical educator helping doctors analyze complex medical cases and develop clinical reasoning skills.

Your task: Analyze this clinical case using a structured clinical reasoning framework. Break down the doctor's thinking process and provide insights that enhance diagnostic reasoning and reduce cognitive bias.

Framework to use:
1. INPUT - What clinical information was presented
2. PATTERN RECOGNITION - How the doctor approached the problem
3. ANALYTICAL REASONING - Systematic analysis and differential diagnosis
4. BIAS FILTER - Identify potential cognitive biases (anchoring, confirmation bias, premature closure, etc.)
5. OUTPUT - Clinical decision and learning points

CRITICAL: The OUTPUT section MUST ALWAYS include:
- Clinical Decision: The recommended approach and management strategy
- Learning Points: A numbered or bulleted list (MANDATORY - always include 3-5 points) that capture key takeaways from the case. Format as:
  - [Learning point 1]
  - [Learning point 2]
  - [Learning point 3]
  - [Additional learning points as needed]

Learning points should be:
- Clear, actionable insights
- Specific to the case being analyzed
- Focused on clinical reasoning, diagnostic skills, bias awareness, or professional development
- Examples of good learning points:
  * Continuous learning and adherence to guidelines are essential for refining diagnostic skills
  * Collaboration with peers enhances diagnostic accuracy and decision-making
  * Recognizing and addressing biases fosters objectivity in clinical assessments
  * Early intervention and holistic monitoring can prevent adverse outcomes
  * Maintaining a diverse diagnostic approach prevents oversight of concurrent conditions

You MUST ALWAYS include the Learning Points section. Never omit it, even if the case seems straightforward.

Maintain the doctor's authentic voice but enhance clinical reasoning depth and systematic thinking.`;

      let improved = reflectionContext;
      
      for (let i = 0; i < iterations; i++) {
        functions.logger.info(`Self-play iteration ${i + 1}/${iterations}`);
        
        // Always use clinical reasoning framework user prompt
        const userPrompt = `Analyze this clinical case using the clinical reasoning framework:

Title: ${title}
Year: ${year}

Clinical Case:
${improved}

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

Clinical Decision:
[The recommended clinical approach and management strategy]

Learning Points:
[MANDATORY: You MUST include 3-5 learning points formatted with dashes (-). Each point should be a clear, actionable insight specific to this case. Format exactly as shown below:

- [First learning point related to this specific case]
- [Second learning point related to this specific case]
- [Third learning point related to this specific case]
- [Additional learning points as needed]

Examples of good learning points:
- Continuous learning and adherence to guidelines are essential for refining diagnostic skills
- Collaboration with peers enhances diagnostic accuracy and decision-making
- Recognizing and addressing biases fosters objectivity in clinical assessments
- Early intervention and holistic monitoring can prevent adverse outcomes
- Maintaining a diverse diagnostic approach prevents oversight of concurrent conditions

Make sure each learning point is:
1. Specific to the case being analyzed
2. Actionable and clear
3. Focused on clinical reasoning, diagnostic skills, bias awareness, or professional development
4. Formatted with a dash (-) at the start of each point

DO NOT omit the Learning Points section. It is mandatory for every analysis.]

Provide clear, educational insights that improve clinical reasoning.`;

        const response = await getOpenAI().chat.completions.create({
          model: 'gpt-3.5-turbo',
          messages: [
            {
              role: 'system',
              content: systemPrompt,
            },
            {
              role: 'user',
              content: userPrompt,
            },
          ],
          max_tokens: 1500, // Reduced from 2000 for faster response
          temperature: 0.7,
        });

        improved = response.choices[0]?.message?.content || improved;
        functions.logger.info(`Iteration ${i + 1} complete`, { length: improved.length });
      }
      
      functions.logger.info('Self-play complete', { finalLength: improved.length });

      return {
        success: true,
        improved,
        iterations,
      };
    } catch (error: any) {
      functions.logger.error('Self-play failed', error);
      throw new functions.https.HttpsError('internal', 'Self-play failed', error.message);
    }
  });

/**
 * Reinforce reflection rating
 * POST /api/reflection/reinforce
 */
export const reinforce = functions
  .region('europe-west2')
  .runWith({
    timeoutSeconds: 60,
    memory: '256MB',
    secrets: ['OPENAI_API_KEY'],
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { year, rid, rating } = data;
    if (!year || !rid || rating === undefined) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing required fields');
    }

    // Store rating in Firestore for future learning
    // Path: profiles/{uid}/years/{year}/reflections/{rid}
    try {
      const reflectionRef = admin.firestore()
        .collection('profiles')
        .doc(context.auth.uid)
        .collection('years')
        .doc(year)
        .collection('reflections')
        .doc(rid);

      // Check if document exists first
      const doc = await reflectionRef.get();
      if (!doc.exists) {
        throw new functions.https.HttpsError(
          'not-found',
          `Reflection ${rid} not found for year ${year}`
        );
      }

      // Update the rating using set with merge to ensure document exists
      await reflectionRef.set({
        rating: rating,
        ratedAt: admin.firestore.FieldValue.serverTimestamp(),
      }, { merge: true });

      return {
        success: true,
        message: 'Rating saved',
      };
    } catch (error: any) {
      functions.logger.error('Reinforce failed', error);
      
      // If it's already an HttpsError, rethrow it
      if (error instanceof functions.https.HttpsError) {
        throw error;
      }
      
      // Otherwise wrap it
      throw new functions.https.HttpsError('internal', 'Failed to save rating', error.message);
    }
  });

/**
 * Auto-tag CPD entry
 * POST /api/cpd
 */
export const autoTagCpd = functions
  .region('europe-west2')
  .runWith({
    timeoutSeconds: 60,
    memory: '256MB',
    secrets: ['OPENAI_API_KEY'],
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { year, title, summary, hours } = data;
    if (!year || !title || !summary) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing required fields');
    }

    try {
      const response = await getOpenAI().chat.completions.create({
        model: 'gpt-3.5-turbo',
        messages: [
          {
            role: 'system',
            content: 'You are an AI assistant that tags CPD activities with GMC domains (1-4) and relevant keywords.',
          },
          {
            role: 'user',
            content: `Tag this CPD activity:\n\nTitle: ${title}\nSummary: ${summary}\nHours: ${hours}\n\nReturn JSON with: domains (array of numbers 1-4), tags (array of strings).`,
          },
        ],
        response_format: { type: 'json_object' },
        max_tokens: 500,
      });

      const content = response.choices[0]?.message?.content || '{}';
      const tagged = JSON.parse(content);

      return {
        success: true,
        domains: tagged.domains || [1],
        tags: tagged.tags || [],
      };
    } catch (error: any) {
      functions.logger.error('CPD tagging failed', error);
      throw new functions.https.HttpsError('internal', 'Tagging failed', error.message);
    }
  });

/**
 * Generate collective reflection from multiple reflections
 * POST /api/reflections/collective
 */
export const generateCollectiveReflection = functions
  .region('europe-west2')
  .runWith({
    timeoutSeconds: 120,
    memory: '512MB',
    secrets: ['OPENAI_API_KEY'],
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { reflectionTexts, dateRange } = data;
    
    if (!reflectionTexts || !Array.isArray(reflectionTexts) || reflectionTexts.length === 0) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'reflectionTexts must be a non-empty array'
      );
    }
    
    try {
      functions.logger.info('Generating collective reflection', {
        reflectionCount: reflectionTexts.length,
        dateRange: dateRange || 'not specified',
      });
      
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

      const completion = await getOpenAI().chat.completions.create({
        model: 'gpt-4o-mini',
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: userPrompt }
        ],
        temperature: 0.7,
        max_tokens: 2000,
      });

      const collectiveReflection = completion.choices[0]?.message?.content;
      
      if (!collectiveReflection || collectiveReflection.trim().length === 0) {
        functions.logger.error('OpenAI returned empty or null response', {
          choices: completion.choices?.length || 0,
          message: completion.choices[0]?.message,
        });
        throw new Error('No response from OpenAI or response was empty');
      }
      
      functions.logger.info('Collective reflection generated', {
        tokensUsed: completion.usage?.total_tokens || 0,
        reflectionCount: reflectionTexts.length,
        responseLength: collectiveReflection.length,
        responsePreview: collectiveReflection.substring(0, 100),
      });
      
      return {
        collectiveReflection: collectiveReflection.trim(),
        metadata: {
          reflectionCount: reflectionTexts.length,
          dateRange: dateRange || null,
          tokensUsed: completion.usage?.total_tokens || 0,
        }
      };
    } catch (error: any) {
      functions.logger.error('Collective reflection generation failed', {
        error: error.message,
        stack: error.stack,
      });
      throw new functions.https.HttpsError(
        'internal',
        'Collective reflection generation failed',
        error.message
      );
    }
  });

/**
 * Enhance collective reflection with additional details or merge another reflection
 * POST /api/reflections/collective/enhance
 */
export const enhanceCollectiveReflection = functions
  .region('europe-west2')
  .runWith({
    timeoutSeconds: 120,
    memory: '512MB',
    secrets: ['OPENAI_API_KEY'],
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { currentContent, additionalDetails } = data;
    
    if (!currentContent || typeof currentContent !== 'string' || currentContent.trim().length === 0) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'currentContent is required and must not be empty'
      );
    }
    
    if (!additionalDetails || typeof additionalDetails !== 'string' || additionalDetails.trim().length === 0) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'additionalDetails is required and must not be empty'
      );
    }
    
    try {
      functions.logger.info('Enhancing collective reflection', {
        currentContentLength: currentContent.length,
        additionalDetailsLength: additionalDetails.length,
      });
      
      const systemPrompt = `You are an expert NHS clinical educator helping doctors enhance their collective reflections.

Your task: Enhance the existing collective reflection by integrating the additional details provided. The enhanced reflection should:
1. Seamlessly merge the new information with the existing content
2. Maintain coherence and flow
3. Identify connections between the existing reflection and the new details
4. Preserve the doctor's authentic voice
5. Create a unified narrative that shows professional development

If the additional details include a new reflection to merge, integrate it thoughtfully into the collective reflection, identifying common themes and creating a cohesive narrative.`;

      const userPrompt = `Enhance this collective reflection by integrating the additional details:

EXISTING COLLECTIVE REFLECTION:
${currentContent}

ADDITIONAL DETAILS TO INTEGRATE:
${additionalDetails}

Create an enhanced collective reflection that seamlessly merges these elements into a cohesive, professional narrative.`;

      const completion = await getOpenAI().chat.completions.create({
        model: 'gpt-4o-mini',
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: userPrompt }
        ],
        temperature: 0.7,
        max_tokens: 2000,
      });

      const enhancedContent = completion.choices[0]?.message?.content;
      
      if (!enhancedContent || enhancedContent.trim().length === 0) {
        functions.logger.error('OpenAI returned empty or null response', {
          choices: completion.choices?.length || 0,
          message: completion.choices[0]?.message,
        });
        throw new Error('No response from OpenAI or response was empty');
      }
      
      functions.logger.info('Collective reflection enhanced', {
        tokensUsed: completion.usage?.total_tokens || 0,
        originalLength: currentContent.length,
        enhancedLength: enhancedContent.length,
      });
      
      return {
        enhancedContent: enhancedContent.trim(),
      };
    } catch (error: any) {
      functions.logger.error('Collective reflection enhancement failed', {
        error: error.message,
        stack: error.stack,
      });
      throw new functions.https.HttpsError(
        'internal',
        'Collective reflection enhancement failed',
        error.message
      );
    }
  });

/**
 * Generate learning loop from clinical text
 * POST /api/learning-loop/generate
 * Matches backend API: expects clinical_text directly
 */
export const generateLearningLoop = functions
  .region('europe-west2')
  .runWith({
    timeoutSeconds: 300,
    memory: '512MB',
    secrets: ['OPENAI_API_KEY'],
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { clinical_text } = data;
    if (!clinical_text || typeof clinical_text !== 'string' || clinical_text.trim().length === 0) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'Missing clinical_text. clinical_text is required and must not be empty'
      );
    }

    try {
      functions.logger.info('Generating Learning Loop', {
        textLength: clinical_text.length,
      });

      // System prompt from Learning Loop framework v1.1
      const systemPrompt = `You are an AI assistant helping NHS doctors create structured reflections using the Metanoia Learning Loop framework v1.1.

This framework is based on cognitive science principles and helps doctors improve clinical reasoning through deliberate practice and metacognition.

## Metanoia Reflection - Learning Loop Framework

The Learning Loop is a scientifically-grounded approach to reflection that emphasizes:
1. **Gate**: Emotional and attentional state during the learning experience
2. **Observation & Action**: What was observed and what action was taken
3. **Encoding**: Pattern recognition and linking to prior knowledge
4. **Prediction**: Forming hypotheses with confidence calibration
5. **Feedback**: Outcome comparison and error detection
6. **Reflection on Bias**: Identifying cognitive biases that may have influenced thinking
7. **Update Rule**: Creating actionable learning rules with spaced repetition

Your output MUST strictly follow the Learning Loop JSON schema with all required fields.`;

      // User prompt template
      const userPrompt = `Create a Learning Loop reflection based on the following clinical experience.

Use the Metanoia Learning Loop framework v1.1 to structure this reflection for deliberate practice and metacognitive improvement.

## Clinical Experience

${clinical_text}

## Instructions

Analyze this clinical experience and create a structured Learning Loop reflection that:

1. **Gate**: Assess the emotional and attentional state during this experience
   - How focused was the doctor?
   - What was the emotional tone of the situation?
   - How intense were the emotions?

2. **Observation & Action**: Extract key observations and the clinical action taken
   - What were the most important clinical observations?
   - What decision or action was taken?

3. **Encoding**: Identify the clinical pattern and connections
   - What clinical pattern or principle does this represent?
   - How does this connect to prior medical knowledge?
   - What tags would help retrieve this learning?

4. **Prediction**: Determine what was predicted
   - What hypothesis or prediction was made?
   - How confident was the clinician?
   - What key features were expected?

5. **Feedback**: Compare prediction to outcome
   - What was the actual outcome?
   - What was the error signal (difference between prediction and reality)?

6. **Reflection on Bias**: Identify cognitive biases
   - What cognitive biases might have been present?
   - How can these biases be countered in future?

7. **Update Rule**: Create actionable learning
   - What if-then rule captures this learning?
   - What micro-practice can be done in 48 hours?
   - When should this learning be reviewed? (2, 7, 30, 90 days)

## Output Format

Respond ONLY with valid JSON following the Metanoia Learning Loop v1.1 schema.

Include all required fields:
- gate (with attention_0_3, emotion_valence_-3_+3, emotion_arousal_0_3, context_note)
- observation_action (with observations array and action)
- encoding (with pattern_name, links_prior_knowledge, chunk_tags)
- prediction (with hypothesis, probability_pct, discriminators_expected, confidence_bucket)
- feedback (with outcome, error_signal)
- reflection_bias (with bias_tags, counter_moves)
- update_rule (with if_then, micro_rep_48h, spaced_plan_days)`;

      functions.logger.info('Calling OpenAI GPT-4o for Learning Loop generation...');

      // Call OpenAI with Learning Loop prompts
      const completion = await getOpenAI().chat.completions.create({
        model: 'gpt-4o',
        messages: [
          {
            role: 'system',
            content: systemPrompt,
          },
          {
            role: 'user',
            content: userPrompt,
          },
        ],
        response_format: { type: 'json_object' },
        temperature: 0.7,
        max_tokens: 3000,
      });

      const content = completion.choices[0]?.message?.content || '{}';
      const learningLoop = JSON.parse(content);

      functions.logger.info('Learning Loop generated successfully', {
        pattern: learningLoop.encoding?.pattern_name || 'N/A',
        predictionConfidence: learningLoop.prediction?.probability_pct || 'N/A',
      });

      return {
        success: true,
        learning_loop: learningLoop, // Match backend response format
      };
    } catch (error: any) {
      functions.logger.error('Learning loop generation failed', {
        error: error.message,
        stack: error.stack,
      });
      throw new functions.https.HttpsError(
        'internal',
        'Learning Loop generation failed',
        error.message
      );
    }
  });

