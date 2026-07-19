import QRCode from 'qrcode';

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
