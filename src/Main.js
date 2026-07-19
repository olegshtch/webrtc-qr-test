import QRCode from 'qrcode';
import { Html5Qrcode } from 'html5-qrcode';

export const createOfferFFI = (onOfferReady) => () => {
  const pc = new RTCPeerConnection({
    iceServers: [{ urls: 'stun:stun.l.google.com:19302' }]
  });

  pc.createDataChannel("chat");

  pc.onicecandidate = (event) => {
    if (!event.candidate) {
      const rawSdp = pc.localDescription.sdp;
      onOfferReady(rawSdp)();
    }
  };

  pc.createOffer()
    .then(offer => pc.setLocalDescription(offer))
    .catch(err => console.error("WebRTC Error:", err));
};

export const renderQRFFI = (canvasElement) => (text) => () => {
  QRCode.toCanvas(canvasElement, text, { width: 400 }, (err) => {
    if (err) console.error(err);
  });
};

export const startScanFFI = (parentElement) => (onScanSuccess) => () => {
  const readerDiv = document.createElement('div');
  readerDiv.id = 'webcam-reader';
  readerDiv.style.width = '100%';
  parentElement.appendChild(readerDiv);

  const html5QrCode = new Html5Qrcode('webcam-reader');
  
  html5QrCode.start(
    { facingMode: 'environment' },
    {
      fps: 10,
      qrbox: (width, height) => {
        const minSize = Math.min(width, height);
        const boxSize = Math.floor(minSize * 0.7);
        return { width: boxSize, height: boxSize };
      }
    },
    (decodedText) => {
      onScanSuccess(decodedText)();
      
      html5QrCode.stop()
        .then(() => readerDiv.remove())
        .catch(err => console.error("Camera stop error:", err));
    },
    (errorMessage) => {
    }
  ).catch(err => {
    console.error("Camera not started:", err);
  });
};
