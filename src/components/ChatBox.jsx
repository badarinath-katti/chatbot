import react, { useState, useEffect, useRef } from "react";
import axios from "axios";
import "bootstrap/dist/css/bootstrap.min.css";
import { useSpeechSynthesis } from "react-speech-kit";

// Get API URL from environment variables or use default
const API_URL = process.env.REACT_APP_API_URL || 'https://mcp-combined-2q3f.onrender.com';
    
const ChatBot = ({ externalMessage }) => {
    const [input, setInput] = useState("");
    const [messages, setMessages] = useState([]);
    const [isLoading, setIsLoading] = useState(false);
    const [error, setError] = useState(null);
    const chatEndRef = useRef(null);
    const { speak } = useSpeechSynthesis();

    useEffect(() => {
        if (externalMessage && externalMessage.trim()) {
            setInput(externalMessage);
        }
    }, [externalMessage]);

    const sendMessage = async (e) => {
        if(!input.trim()) return;

        const userMessage = {text: input, sender: "user"};
        setMessages((prevMessages) => [...prevMessages, userMessage]);
        setInput("");
        setIsLoading(true);
        setError(null);

        try {
            // Configure axios with proper headers and timeout
            const response = await axios.post(`${API_URL}/chat`, 
                { message: input },
                {
                    headers: {
                        'Content-Type': 'application/json',
                        'Accept': 'application/json'
                    },
                    timeout: 30000, // 30 second timeout
                    withCredentials: false // Important for CORS
                }
            );
            
            const botMessage = {text: response.data, sender: "bot"};
            setMessages((prevMessages) => [...prevMessages, botMessage]);
            
            // Speak the response
            speak({ text: botMessage.text });
            
        } catch (error) {
            console.error("API Error:", error);
            
            let errorMessage = "Sorry, I'm having trouble connecting to the server.";
            
            if (error.code === 'ECONNABORTED') {
                errorMessage = "Request timed out. Please try again.";
            } else if (error.response) {
                // Server responded with error status
                errorMessage = `Server error: ${error.response.status}. Please try again later.`;
            } else if (error.request) {
                // Network error or CORS issue
                errorMessage = "Network error. Please check your connection and try again.";
            }
            
            const errorMsg = {text: errorMessage, sender: "bot"};
            setMessages((prevMessages) => [...prevMessages, errorMsg]);
            setError(error.message);
        } finally {
            setIsLoading(false);
        }
    };

    useEffect(() => {
        chatEndRef.current?.scrollIntoView({ behavior: "smooth" });
    }, [messages]);

    return (
        <div className="container mt-5">
            <div className="card shadow-1g">
                <div className="card-header bg-primary text-white text-center">
                    <h1>Chatbot</h1>
                    {error && (
                        <div className="alert alert-warning alert-sm mt-2 mb-0" role="alert">
                            <small>Connection issue detected. Retrying may help.</small>
                        </div>
                    )}
                </div>

                <div className="card-body chat-box" style={{ height: "400px", overflowY: "auto" }}>
                   {messages.map((message, index) => (
                        <div key={index} className={`d-flex mb-3 ${message.sender==="user"? "justify-content-end" : "justify-content-start"}`}>
                            <div className={`p-3 rounded shadow ${message.sender==="user"? "bg-primary text-white border-0" : "bg-secondary text-white border-0"}`} style={{maxWidth: "75%"}}>
                                {message.text}
                            </div>
                        </div>
                    ))}
                    
                    {isLoading && (
                        <div className="d-flex justify-content-start mb-3">
                            <div className="p-3 rounded shadow bg-light border">
                                <div className="spinner-border spinner-border-sm me-2" role="status">
                                    <span className="visually-hidden">Loading...</span>
                                </div>
                                Thinking...
                            </div>
                        </div>
                    )}
                    
                    <div ref={chatEndRef} />
                </div>

                <div className="card-footer">
                    <div className="input-group">
                        <input
                            type="text"
                            className="form-control"
                            placeholder="Type your message..."
                            value={input}
                            onChange={(e) => setInput(e.target.value)}
                            onKeyPress={(e) => e.key === "Enter" && !isLoading && sendMessage(e)}
                            onKeyDown={(e => {e.key === "Enter" && !isLoading && sendMessage(e)})}
                            disabled={isLoading}
                        />
                        <button 
                            className="btn btn-primary" 
                            onClick={sendMessage}
                            disabled={isLoading || !input.trim()}
                        >
                            {isLoading ? (
                                <>
                                    <span className="spinner-border spinner-border-sm me-1" role="status"></span>
                                    Sending...
                                </>
                            ) : (
                                'Send'
                            )}
                        </button>
                    </div>
                </div>
            </div>
            </div>   
    );
};

export default ChatBot;