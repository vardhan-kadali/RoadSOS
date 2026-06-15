const { GoogleGenerativeAI } = require('@google/generative-ai');

const ai = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);
const model = ai.getGenerativeModel({ model: 'gemini-1.5-flash' });

// @desc    Calculate risk score using Gemini AI
// @route   POST /api/ai/risk-score
// @access  Private
const processRiskScore = async (req, res, next) => {
  try {
    const { impactForce, rotationForce, speedChange, inactivityDuration } = req.body;

    if (impactForce === undefined) {
      res.status(400);
      throw new Error('Please provide sensor data for risk assessment');
    }

    const promptText = `
You are an emergency accident detection system. Given this sensor data:
- Impact force: ${impactForce} m/s²
- Rotation: ${rotationForce || 0} rad/s
- Speed drop: ${speedChange || 0} km/h
- Post-impact inactivity: ${inactivityDuration || 0} seconds

Respond strictly in JSON format with no markdown wrappers or extra text.
Required JSON shape: { "score": 0-100, "severity": "MINOR"|"MODERATE"|"SEVERE"|"CRITICAL", "explanations": ["reason1", "reason2"] }
    `;

    const result = await model.generateContent(promptText);
    const response = await result.response;

    // Strip markdown formatting if the model still returns it
    let rawText = response.text();
    rawText = rawText.replace(/```json/g, '').replace(/```/g, '').trim();
    
    const parsedData = JSON.parse(rawText);

    res.status(200).json({
      success: true,
      data: {
        score: parsedData.score,
        severity: parsedData.severity,
        explanations: parsedData.explanations
      }
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Chat with Gemini AI as a safety assistant
// @route   POST /api/ai/assistant
// @access  Private
const assistantChat = async (req, res, next) => {
  try {
    const { message, context } = req.body;

    if (!message) {
      res.status(400);
      throw new Error('Please provide a message');
    }

    const promptText = `
You are a voice-first emergency medical and safety assistant named RoadSOS AI. 
The user has just been in a potential car accident.
Accident Context: Severity is ${context?.severity || 'UNKNOWN'}, Risk Score is ${context?.riskScore || 'UNKNOWN'}.

The user says: "${message}"

Provide a brief, spoken response (1-3 sentences) with clear, actionable first-aid or safety guidance.
Be reassuring and calm. Do not use complex formatting since this will be spoken aloud via Text-to-Speech.
    `;

    const result = await model.generateContent(promptText);
    const response = await result.response;

    res.status(200).json({
      success: true,
      data: {
        text: response.text().trim()
      }
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  processRiskScore,
  assistantChat
};
