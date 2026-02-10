import React from "react";
import { QRCodeSVG } from "qrcode.react";
import { X, Download, Copy } from "lucide-react";

const SpaceQRDialog = ({ space, onClose }) => {
  if (!space) return null;

  const downloadQR = () => {
    const svg = document.getElementById("space-qr-code");
    if (!svg) return;

    // Create a canvas to convert SVG to PNG
    const canvas = document.createElement("canvas");
    const ctx = canvas.getContext("2d");
    const loader = new Image();

    // Create blob URL from SVG
    const svgData = new XMLSerializer().serializeToString(svg);
    const blob = new Blob([svgData], { type: "image/svg+xml;charset=utf-8" });
    const url = URL.createObjectURL(blob);

    loader.onload = () => {
      canvas.width = loader.width;
      canvas.height = loader.height;
      ctx.fillStyle = "white"; // White background
      ctx.fillRect(0, 0, canvas.width, canvas.height);
      ctx.drawImage(loader, 0, 0);

      const pngUrl = canvas.toDataURL("image/png");
      const downloadLink = document.createElement("a");
      downloadLink.href = pngUrl;
      downloadLink.download = `QR-${space.name.replace(/\s+/g, "-")}.png`;
      document.body.appendChild(downloadLink);
      downloadLink.click();
      document.body.removeChild(downloadLink);
      URL.revokeObjectURL(url);
    };

    loader.src = url;
  };

  const copySpaceId = () => {
    navigator.clipboard.writeText(space.id);
    // You might want to show a toast here in a real app
    alert("Space ID copied to clipboard!");
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/50 backdrop-blur-sm">
      <div className="bg-white dark:bg-gray-800 rounded-2xl shadow-xl w-full max-w-sm overflow-hidden border border-gray-200 dark:border-gray-700 animate-in fade-in zoom-in duration-200">
        {/* Header */}
        <div className="flex items-center justify-between p-4 border-b border-gray-100 dark:border-gray-700">
          <h3 className="text-lg font-semibold text-gray-900 dark:text-white">
            Access QR Code
          </h3>
          <button
            onClick={onClose}
            className="p-2 text-gray-400 hover:text-gray-500 hover:bg-gray-100 dark:hover:bg-gray-700 rounded-full transition-colors"
          >
            <X size={20} />
          </button>
        </div>

        {/* Content */}
        <div className="p-6 flex flex-col items-center gap-6">
          <div className="bg-white p-4 rounded-xl border-2 border-dashed border-gray-200 shadow-sm">
            <QRCodeSVG
              id="space-qr-code"
              value={space.id}
              size={200}
              level="H"
              includeMargin={true}
            />
          </div>

          <div className="text-center space-y-1">
            <h4 className="font-medium text-gray-900 dark:text-gray-100 text-lg">
              {space.name}
            </h4>
            <div
              className="flex items-center justify-center gap-2 text-sm text-gray-500 font-mono bg-gray-100 dark:bg-gray-900 px-3 py-1 rounded-full cursor-pointer hover:bg-gray-200 dark:hover:bg-gray-800 transition-colors"
              onClick={copySpaceId}
              title="Click to copy ID"
            >
              <span>{space.id}</span>
              <Copy size={12} />
            </div>
            <p className="text-sm text-gray-500">Scan to check in</p>
          </div>

          <button
            onClick={downloadQR}
            className="flex items-center gap-2 px-6 py-2.5 bg-[#BCFF00] hover:bg-[#aef000] text-black font-semibold rounded-xl transition-all shadow-sm active:scale-95 w-full justify-center"
          >
            <Download size={18} />
            Download PNG
          </button>
        </div>
      </div>
    </div>
  );
};

export default SpaceQRDialog;
