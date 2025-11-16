import React from 'react';
import logo from './logo.svg';
import './App.css';
import useSpeechRecognition from './hooks/useSpeechRecognition';
import ChatBot from './components/ChatBox';

function App() {

  const { text, setText, finalText, isListening, startListening, stopListening, hasRecognitionSupport } = useSpeechRecognition();

  console.log("App Rendered. V-2" + text);

  return (
    <div className="App">
      {hasRecognitionSupport ? (
      <>
        <div className="speech-controls">
          <button 
            className="speech-button start-button" 
            onClick={startListening} 
            disabled={isListening}
          >
            Start Listening
          </button>
          <button 
            className="speech-button stop-button" 
            onClick={stopListening} 
            disabled={!isListening}
          >
            Stop Listening
          </button>
        </div>
        {isListening ? (
          <div className="listening-indicator">
            <span className="listening-text">🎤 Listening...</span>
          </div>
        ): null}
      
        {/*text*/}
        {/* XML-style snippet commented out inside a div:
            <textarea
              value={text}
              onChange={(e) => setText(e.target.value)}
              rows={8}
              style={{ width: '100%' }}
              placeholder="Speech will appear here..."
            />
        */}        
      </> 
      ) : (
        <div className="no-support-message">
          <span>⚠️ Your browser does not support Speech Recognition.</span>
        </div>
      )}

      <div className="chatbot-container">
        <ChatBot externalMessage={finalText} />
      </div>
    </div>
  );
}

export default App;
