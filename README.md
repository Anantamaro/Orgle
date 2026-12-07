# GreenLoop

GreenLoop lets you take or upload a photo of organic waste and asks Gemini for an identification and practical recycling suggestions.

## Run the app

Create a Gemini API key in Google AI Studio and paste it into the `geminiApiKey` constant near the top of `lib/main.dart`. Save the file and fully restart the app. The app uses the Gemini `generateContent` API with an inline image and expects a JSON response.

For a public or production app, send requests through a backend that keeps the Gemini key private. A key placed in client-side code can be extracted from the built app.
