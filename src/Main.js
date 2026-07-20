import QRCode from 'qrcode';
import { Html5Qrcode } from 'html5-qrcode';
import { deflate, inflate } from 'pako';
import base45 from 'base45';

const compressAndEncode = (text) => {
  const compressed = deflate(text);
  return base45.encode(compressed);
};

const decodeAndDecompress = (encodedText) => {
  const decodedBytes = base45.decode(encodedText);
  return inflate(decodedBytes, { to: 'string' });
};

export const createOfferFFI = (onOfferReady) => () => {
  const pc = new RTCPeerConnection({
    iceServers: [{ urls: 'stun:stun.l.google.com:19302' }]
  });

  pc.createDataChannel("chat");

  pc.onicecandidate = (event) => {
    if (!event.candidate) {
      const rawSdp = pc.localDescription.sdp;
      onOfferReady(compressAndEncode(rawSdp))();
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

export const startScanFFI = (parentElement) => (onScanSuccess) => (onScanError) => () => {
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
      onScanSuccess(decodeAndDecompress(decodedText))();
      
      html5QrCode.stop()
        .then(() => readerDiv.remove())
        .catch(err => onScanError("Camera stop error: " + (err.message || err))());
    },
    (errorMessage) => {
      onScanError("Scan error: " + errorMessage)();
    }
  ).catch(err => {
    onScanError("Camera not started: " + (err.message || err))();
  });
};
