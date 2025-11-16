import { useEffect, useState } from "react";

let recognition: any = null;

if ('webkitSpeechRecognition' in window) {
    recognition = new (window as any).webkitSpeechRecognition();
    recognition.continuous = true;
    recognition.interimResults = true;
    recognition.lang = 'en-US';
}

const useSpeechRecognition = () => {
    const [text, setText] = useState("");
    const [finalText, setFinalText] = useState("");
    const [isListening, setIsListening] = useState(false);
    const hasRecognitionSupport = recognition !== null;

    useEffect(() => {
        if (!hasRecognitionSupport) return;

        recognition.onresult = (event: any) => {
            console.log("Recognition Result Event", event);

            let interimTranscript = "";
            let finalText = "";

            let finalTranscript = "";
            for (let i = event.resultIndex; i < event.results.length; i++) {
                finalTranscript += event.results[i][0].transcript;

                if (event.results[i].isFinal) {
                    finalText = finalTranscript;
                    setFinalText(finalText);
                }
            }
            setText(finalTranscript);
            //recognition.stop();
            //setIsListening(false);
        };
    }, []);

    const startListening = () => {
        if (!hasRecognitionSupport) return;
        setText("");
        setIsListening(true);
        recognition.start();
    };

    const stopListening = () => {
        if (!hasRecognitionSupport) return;
        setIsListening(false);
        recognition.stop();
    };

    return { text, setText, finalText, isListening, startListening, stopListening, hasRecognitionSupport };
};

export default useSpeechRecognition;




