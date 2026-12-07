(()=>{'use strict';
function speakInto(targetId,button){
 const Speech=window.SpeechRecognition||window.webkitSpeechRecognition;
 const target=document.getElementById(targetId);
 if(!target){return}
 if(!Speech){alert('Voice input is not supported in this browser. You can still use the normal product fields.');return}
 const rec=new Speech();rec.lang='en-NG';rec.interimResults=false;rec.maxAlternatives=1;
 const old=button.textContent;button.textContent='Listening…';button.disabled=true;
 rec.onresult=e=>{const words=e.results?.[0]?.[0]?.transcript||'';target.value=target.value.trim()?target.value.trim()+' '+words:words;target.dispatchEvent(new Event('input',{bubbles:true}));};
 rec.onerror=e=>{alert(e.error==='not-allowed'?'Allow microphone access to use voice input.':'Could not capture voice. Please try again.');};
 rec.onend=()=>{button.textContent=old;button.disabled=false;};
 try{rec.start()}catch{button.textContent=old;button.disabled=false;alert('Voice input could not start. Try again.')}
}
document.addEventListener('click',e=>{const b=e.target.closest('[data-voice-target]');if(b){e.preventDefault();speakInto(b.dataset.voiceTarget,b)}});
window.SmartMartVoiceInput={supported:()=>!!(window.SpeechRecognition||window.webkitSpeechRecognition)};
})();