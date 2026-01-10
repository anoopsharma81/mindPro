/**
 * AI Provider Abstraction Layer
 * Supports both OpenAI (GPT) and Google (Gemini) APIs
 * Allows easy switching between providers via environment variable
 */

import OpenAI from 'openai';
import { GoogleGenerativeAI } from '@google/generative-ai';

// AI Provider Types
export const AI_PROVIDERS = {
  OPENAI: 'openai',
  GEMINI: 'gemini'
};

/**
 * Get current AI provider from environment
 */
export function getCurrentProvider() {
  return process.env.AI_PROVIDER?.toLowerCase() || AI_PROVIDERS.GEMINI; // Default to Gemini
}

/**
 * Unified AI Provider Class
 * Abstracts OpenAI and Gemini APIs behind a common interface
 */
export class AIProvider {
  constructor() {
    this.provider = getCurrentProvider();
    this.openai = null;
    this.gemini = null;
    
    console.log(`🤖 AI Provider initialized: ${this.provider.toUpperCase()}`);
  }

  /**
   * Initialize OpenAI client
   */
  getOpenAI() {
    if (!this.openai) {
      const apiKey = process.env.OPENAI_API_KEY;
      if (!apiKey) {
        throw new Error('OPENAI_API_KEY environment variable not set');
      }
      this.openai = new OpenAI({ apiKey });
    }
    return this.openai;
  }

  /**
   * Initialize Gemini client
   */
  getGemini() {
    if (!this.gemini) {
      const apiKey = process.env.GEMINI_API_KEY;
      if (!apiKey) {
        throw new Error('GEMINI_API_KEY environment variable not set');
      }
      this.gemini = new GoogleGenerativeAI(apiKey);
    }
    return this.gemini;
  }

  /**
   * Convert OpenAI messages format to Gemini format
   */
  convertMessagesToGemini(messages) {
    // Gemini uses a different format than OpenAI
    // For system messages, we prepend them to the first user message
    let systemPrompt = '';
    const geminiMessages = [];

    for (const msg of messages) {
      if (msg.role === 'system') {
        systemPrompt = msg.content + '\n\n';
      } else if (msg.role === 'user') {
        geminiMessages.push({
          role: 'user',
          parts: [{ text: systemPrompt + msg.content }]
        });
        systemPrompt = ''; // Clear after first use
      } else if (msg.role === 'assistant') {
        geminiMessages.push({
          role: 'model',
          parts: [{ text: msg.content }]
        });
      }
    }

    return geminiMessages;
  }

  /**
   * Map OpenAI model names to Gemini equivalents
   */
  mapModelToGemini(openaiModel) {
    const modelMap = {
      'gpt-4o': 'gemini-1.5-pro-002',
      'gpt-4': 'gemini-1.5-pro-002',
      'gpt-4o-mini': 'gemini-1.5-flash-002',
      'gpt-3.5-turbo': 'gemini-1.5-flash-002'
    };
    return modelMap[openaiModel] || 'gemini-1.5-flash-002';
  }

  /**
   * Unified chat completion interface
   * Works with both OpenAI and Gemini
   */
  async chatCompletion({ model, messages, temperature = 0.7, max_tokens = 1500, response_format = null }) {
    if (this.provider === AI_PROVIDERS.OPENAI) {
      return await this.openaiChatCompletion({ model, messages, temperature, max_tokens, response_format });
    } else {
      return await this.geminiChatCompletion({ model, messages, temperature, max_tokens, response_format });
    }
  }

  /**
   * OpenAI chat completion
   */
  async openaiChatCompletion({ model, messages, temperature, max_tokens, response_format }) {
    const openai = this.getOpenAI();
    
    const params = {
      model,
      messages,
      temperature,
      max_tokens
    };

    if (response_format) {
      params.response_format = response_format;
    }

    const completion = await openai.chat.completions.create(params);

    return {
      content: completion.choices[0].message.content,
      usage: {
        prompt_tokens: completion.usage.prompt_tokens,
        completion_tokens: completion.usage.completion_tokens,
        total_tokens: completion.usage.total_tokens
      },
      model: completion.model,
      provider: AI_PROVIDERS.OPENAI
    };
  }

  /**
   * Gemini chat completion
   */
  async geminiChatCompletion({ model, messages, temperature, max_tokens, response_format }) {
    const gemini = this.getGemini();
    const geminiModel = this.mapModelToGemini(model);
    
    // Configure generation settings
    const generationConfig = {
      temperature,
      maxOutputTokens: max_tokens,
    };

    // If JSON output is requested, configure accordingly
    if (response_format?.type === 'json_object') {
      generationConfig.responseMimeType = 'application/json';
    }

    const modelInstance = gemini.getGenerativeModel({ 
      model: geminiModel,
      generationConfig
    });

    // Convert OpenAI message format to Gemini format
    const geminiMessages = this.convertMessagesToGemini(messages);
    
    // For single-turn conversations (most common case)
    if (geminiMessages.length === 1) {
      const result = await modelInstance.generateContent(geminiMessages[0].parts[0].text);
      const response = await result.response;
      const text = response.text();

      return {
        content: text,
        usage: {
          prompt_tokens: response.usageMetadata?.promptTokenCount || 0,
          completion_tokens: response.usageMetadata?.candidatesTokenCount || 0,
          total_tokens: response.usageMetadata?.totalTokenCount || 0
        },
        model: geminiModel,
        provider: AI_PROVIDERS.GEMINI
      };
    } else {
      // For multi-turn conversations
      const chat = modelInstance.startChat({
        history: geminiMessages.slice(0, -1)
      });
      
      const lastMessage = geminiMessages[geminiMessages.length - 1];
      const result = await chat.sendMessage(lastMessage.parts[0].text);
      const response = await result.response;
      const text = response.text();

      return {
        content: text,
        usage: {
          prompt_tokens: response.usageMetadata?.promptTokenCount || 0,
          completion_tokens: response.usageMetadata?.candidatesTokenCount || 0,
          total_tokens: response.usageMetadata?.totalTokenCount || 0
        },
        model: geminiModel,
        provider: AI_PROVIDERS.GEMINI
      };
    }
  }

  /**
   * Vision API - Image analysis
   * Works with both OpenAI Vision and Gemini Vision
   */
  async visionAnalysis({ imageUrl, prompt, model = 'gpt-4o', max_tokens = 2000 }) {
    if (this.provider === AI_PROVIDERS.OPENAI) {
      return await this.openaiVision({ imageUrl, prompt, model, max_tokens });
    } else {
      return await this.geminiVision({ imageUrl, prompt, model, max_tokens });
    }
  }

  /**
   * OpenAI Vision API
   */
  async openaiVision({ imageUrl, prompt, model, max_tokens }) {
    const openai = this.getOpenAI();

    const completion = await openai.chat.completions.create({
      model,
      messages: [
        {
          role: 'user',
          content: [
            { type: 'text', text: prompt },
            { type: 'image_url', image_url: { url: imageUrl } }
          ]
        }
      ],
      response_format: { type: 'json_object' },
      max_tokens
    });

    return {
      content: completion.choices[0].message.content,
      usage: {
        prompt_tokens: completion.usage.prompt_tokens,
        completion_tokens: completion.usage.completion_tokens,
        total_tokens: completion.usage.total_tokens
      },
      model: completion.model,
      provider: AI_PROVIDERS.OPENAI
    };
  }

  /**
   * Gemini Vision API
   */
  async geminiVision({ imageUrl, prompt, model, max_tokens }) {
    const gemini = this.getGemini();
    const geminiModel = this.mapModelToGemini(model);

    // Download image and convert to base64
    const imageResponse = await fetch(imageUrl);
    const imageBuffer = await imageResponse.arrayBuffer();
    const base64Image = Buffer.from(imageBuffer).toString('base64');
    
    // Determine MIME type from URL or response
    const mimeType = imageResponse.headers.get('content-type') || 'image/jpeg';

    const modelInstance = gemini.getGenerativeModel({ 
      model: geminiModel,
      generationConfig: {
        maxOutputTokens: max_tokens,
        responseMimeType: 'application/json'
      }
    });

    const result = await modelInstance.generateContent([
      {
        inlineData: {
          data: base64Image,
          mimeType
        }
      },
      { text: prompt }
    ]);

    const response = await result.response;
    const text = response.text();

    return {
      content: text,
      usage: {
        prompt_tokens: response.usageMetadata?.promptTokenCount || 0,
        completion_tokens: response.usageMetadata?.candidatesTokenCount || 0,
        total_tokens: response.usageMetadata?.totalTokenCount || 0
      },
      model: geminiModel,
      provider: AI_PROVIDERS.GEMINI
    };
  }

  /**
   * Audio transcription
   * Only supported by OpenAI (Whisper)
   */
  async transcribeAudio({ audioFile, language = 'en' }) {
    if (this.provider === AI_PROVIDERS.GEMINI) {
      // Gemini doesn't have audio transcription yet, fall back to OpenAI
      console.warn('⚠️  Audio transcription not available in Gemini, using OpenAI Whisper');
    }

    const openai = this.getOpenAI();
    
    const transcription = await openai.audio.transcriptions.create({
      file: audioFile,
      model: 'whisper-1',
      language,
      response_format: 'verbose_json',
    });

    return {
      text: transcription.text,
      confidence: transcription.segments?.length > 0 
        ? transcription.segments.reduce((sum, seg) => sum + (seg.confidence || 0), 0) / transcription.segments.length
        : 0.8,
      language: transcription.language || 'en',
      duration: transcription.duration || 0,
      provider: AI_PROVIDERS.OPENAI // Always OpenAI for audio
    };
  }

  /**
   * Get health status of configured providers
   */
  getHealthStatus() {
    const status = {
      currentProvider: this.provider,
      providers: {}
    };

    // Check OpenAI
    status.providers.openai = {
      configured: !!process.env.OPENAI_API_KEY,
      status: process.env.OPENAI_API_KEY ? 'ok' : 'not_configured',
      active: this.provider === AI_PROVIDERS.OPENAI
    };

    // Check Gemini
    status.providers.gemini = {
      configured: !!process.env.GEMINI_API_KEY,
      status: process.env.GEMINI_API_KEY ? 'ok' : 'not_configured',
      active: this.provider === AI_PROVIDERS.GEMINI
    };

    return status;
  }
}

// Export singleton instance
export const aiProvider = new AIProvider();
