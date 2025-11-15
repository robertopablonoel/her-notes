const {onCall} = require("firebase-functions/v2/https");
const {defineSecret} = require("firebase-functions/params");
const admin = require("firebase-admin");
const OpenAI = require("openai");
const axios = require("axios");
const FormData = require("form-data");

admin.initializeApp();

// Define the OpenAI API key secret
const openaiApiKey = defineSecret("OPENAI_API_KEY");

/**
 * Transcribe audio using OpenAI Whisper API
 */
exports.transcribe = onCall({secrets: [openaiApiKey]}, async (request) => {
  try {
    const {audioUrl} = request.data;

    if (!audioUrl) {
      throw new Error("audioUrl is required");
    }

    console.log("Transcribing audio from:", audioUrl);

    // Download audio file from Firebase Storage
    const bucket = admin.storage().bucket();
    const file = bucket.file(audioUrl);
    const [buffer] = await file.download();

    // Create form data for OpenAI Whisper API
    const formData = new FormData();
    formData.append("file", buffer, {
      filename: "audio.m4a",
      contentType: "audio/m4a",
    });
    formData.append("model", "whisper-1");

    // Call OpenAI Whisper API
    const apiKey = openaiApiKey.value().trim();
    const response = await axios.post(
        "https://api.openai.com/v1/audio/transcriptions",
        formData,
        {
          headers: {
            ...formData.getHeaders(),
            "Authorization": `Bearer ${apiKey}`,
          },
        },
    );

    console.log("Transcription complete");

    return {
      success: true,
      text: response.data.text,
    };
  } catch (error) {
    console.error("Transcription error:", error);
    throw new Error(`Transcription failed: ${error.message}`);
  }
});

/**
 * Generate meeting notes from transcript using GPT-4
 */
exports.summarize = onCall({secrets: [openaiApiKey]}, async (request) => {
  try {
    const {transcript} = request.data;

    if (!transcript) {
      throw new Error("transcript is required");
    }

    console.log("Generating meeting notes...");

    // Initialize OpenAI with the secret
    const openai = new OpenAI({
      apiKey: openaiApiKey.value().trim(),
    });

    const systemPrompt = `You are an expert at analyzing meeting transcripts and creating structured, actionable meeting minutes.

Your task is to:
1. Identify and summarize key discussion points
2. Extract action items with clear owners (if mentioned)
3. Highlight important decisions made
4. Note any questions or issues that remain unresolved
5. Capture important deadlines or timelines mentioned

Format the output as markdown with clear sections:
- **Summary**: Brief overview of the meeting
- **Key Points**: Main topics discussed
- **Decisions**: Important decisions made
- **Action Items**: Tasks to be completed (with owners if mentioned)
- **Open Questions**: Unresolved issues or questions`;

    const userPrompt = `Please analyze this transcript and create structured meeting minutes:

${transcript}`;

    const completion = await openai.chat.completions.create({
      model: "gpt-4o-mini",
      messages: [
        {role: "system", content: systemPrompt},
        {role: "user", content: userPrompt},
      ],
      temperature: 0.5,
      max_tokens: 2000,
    });

    const notes = completion.choices[0].message.content;

    console.log("Meeting notes generated");

    return {
      success: true,
      notes: notes,
    };
  } catch (error) {
    console.error("Summarization error:", error);
    throw new Error(`Summarization failed: ${error.message}`);
  }
});

/**
 * Chat with AI about meeting notes
 */
exports.chat = onCall({secrets: [openaiApiKey]}, async (request) => {
  try {
    const {transcript, notes, messages, question} = request.data;

    if (!question) {
      throw new Error("question is required");
    }

    console.log("Processing chat question...");

    // Initialize OpenAI with the secret
    const openai = new OpenAI({
      apiKey: openaiApiKey.value().trim(),
    });

    // Build context from transcript and notes
    let context = "You are a helpful assistant that answers questions about a meeting.\n\n";

    if (transcript) {
      context += `TRANSCRIPT:\n${transcript}\n\n`;
    }

    if (notes) {
      context += `MEETING NOTES:\n${notes}\n\n`;
    }

    context += "Based on the above information, please answer the following question accurately and concisely.";

    // Build conversation messages
    const conversationMessages = [
      {role: "system", content: context},
    ];

    // Add conversation history (last 10 messages)
    if (messages && Array.isArray(messages)) {
      const recentMessages = messages.slice(-10);
      for (const msg of recentMessages) {
        conversationMessages.push({
          role: msg.type === "user" ? "user" : "assistant",
          content: msg.content,
        });
      }
    }

    // Add current question
    conversationMessages.push({
      role: "user",
      content: question,
    });

    // Call OpenAI
    const completion = await openai.chat.completions.create({
      model: "gpt-4o-mini",
      messages: conversationMessages,
      temperature: 0.7,
      max_tokens: 500,
    });

    const answer = completion.choices[0].message.content;

    console.log("Chat response generated");

    return {
      success: true,
      answer: answer,
    };
  } catch (error) {
    console.error("Chat error:", error);
    throw new Error(`Chat failed: ${error.message}`);
  }
});
