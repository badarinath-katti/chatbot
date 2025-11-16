import React from 'react';
import logo from './logo.svg';
import './App.css';
import useSpeechRecognition from './hooks/useSpeechRecognition';
import ChatBot from './components/ChatBox';

function App() {

  const { text, setText, finalText, isListening, startListening, stopListening, hasRecognitionSupport } = useSpeechRecognition();

  console.log("App Rendered" + text);

  return (
    <div className="App">
      {hasRecognitionSupport ? (
      <>
        <div>
          <button onClick={startListening} disabled={isListening}>Start Listening</button>
          <button onClick={stopListening} disabled={!isListening}>Stop Listening</button>
        </div>
        {isListening ? (<div>Listening...</div>): null}
      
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
        <div>Your browser does not support Speech Recognition.</div>
      ) 

      }


      <ChatBot externalMessage={finalText} />

    </div>
  );
}

export default App;
