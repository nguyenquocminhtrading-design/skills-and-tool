'use client';

import React, { useEffect, useRef, useState, useCallback } from 'react';

interface VideoScrubViewerProps {
  totalFrames?: number;
  framePrefix?: string;
  frameExtension?: string;
  className?: string;
  captionText?: string;
}

export const VideoScrubViewer: React.FC<VideoScrubViewerProps> = ({
  totalFrames = 60,
  framePrefix = '/frames/frame_',
  frameExtension = '.webp',
  className = '',
  captionText = 'Minh họa concept, không mô tả cấu tạo chính thức của sản phẩm.'
}) => {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const containerRef = useRef<HTMLDivElement | null>(null);
  
  const [currentFrame, setCurrentFrame] = useState<number>(1);
  const [imagesLoaded, setImagesLoaded] = useState<boolean>(false);
  const [isReducedMotion, setIsReducedMotion] = useState<boolean>(false);
  
  // Cache lưu trữ các HTMLImageElement
  const imagesRef = useRef<Map<number, HTMLImageElement>>(new Map());
  const lastDrawnFrameRef = useRef<number>(1);

  // Tạo URL cho từng frame (định dạng 3 chữ số: 001, 002...)
  const getFrameUrl = useCallback((index: number) => {
    const padIndex = String(index).padStart(3, '0');
    return `${framePrefix}${padIndex}${frameExtension}`;
  }, [framePrefix, frameExtension]);

  // Kiểm tra prefers-reduced-motion
  useEffect(() => {
    const mediaQuery = window.matchMedia('(prefers-reduced-motion: reduce)');
    setIsReducedMotion(mediaQuery.matches);
    const handler = (e: MediaQueryListEvent) => setIsReducedMotion(e.matches);
    mediaQuery.addEventListener('change', handler);
    return () => mediaQuery.removeEventListener('change', handler);
  }, []);

  // 1. Tải frame 1 đầu tiên ngay lập tức (LCP poster)
  useEffect(() => {
    const firstImg = new Image();
    firstImg.src = getFrameUrl(1);
    firstImg.onload = () => {
      imagesRef.current.set(1, firstImg);
      drawFrame(1);
      setImagesLoaded(true);
      
      // Sau khi frame 1 xong, tải dần các frame còn lại lúc rảnh
      if ('requestIdleCallback' in window) {
        window.requestIdleCallback(() => preloadRemainingFrames());
      } else {
        setTimeout(preloadRemainingFrames, 200);
      }
    };
  }, [getFrameUrl]);

  // Tải ngầm các frame còn lại
  const preloadRemainingFrames = () => {
    for (let i = 2; i <= totalFrames; i++) {
      if (!imagesRef.current.has(i)) {
        const img = new Image();
        img.src = getFrameUrl(i);
        img.onload = () => {
          imagesRef.current.set(i, img);
        };
      }
    }
  };

  // Vẽ frame lên Canvas
  const drawFrame = (frameIndex: number) => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    // Lấy ảnh của frame hiện tại, nếu chưa tải xong thì giữ frame gần nhất (tránh nháy trắng)
    const img = imagesRef.current.get(frameIndex) || imagesRef.current.get(lastDrawnFrameRef.current);
    if (img && img.complete) {
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
      lastDrawnFrameRef.current = frameIndex;
    }
  };

  // Cập nhật khi currentFrame đổi
  useEffect(() => {
    requestAnimationFrame(() => drawFrame(currentFrame));
  }, [currentFrame]);

  // Điều khiển thanh kéo chạm (Slider Touch / Slider UI)
  const handleSliderChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const frame = parseInt(e.target.value, 10);
    setCurrentFrame(frame);
  };

  // Điều khiển bằng phím mũi tên
  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'ArrowRight' || e.key === 'ArrowUp') {
      setCurrentFrame(prev => Math.min(prev + 1, totalFrames));
    } else if (e.key === 'ArrowLeft' || e.key === 'ArrowDown') {
      setCurrentFrame(prev => Math.max(prev - 1, 1));
    }
  };

  return (
    <div 
      ref={containerRef} 
      className={`canvas-scrub-container relative flex flex-col items-center justify-center ${className}`}
      onKeyDown={handleKeyDown}
      tabIndex={0}
      aria-label="3D Product Interaction Viewer"
    >
      {/* Khung Canvas hiển thị chuỗi khung hình */}
      <div className="relative w-full aspect-square max-w-[600px] overflow-hidden rounded-xl border border-slate-200 dark:border-slate-800 bg-slate-50 dark:bg-slate-900/50">
        <canvas
          ref={canvasRef}
          width={1080}
          height={1080}
          className="w-full h-full object-contain"
        />
        
        {/* Caption bắt buộc theo quy chuẩn minh bạch */}
        {captionText && (
          <div className="absolute bottom-2 left-2 right-2 text-center text-[11px] text-slate-500 dark:text-slate-400 bg-white/70 dark:bg-black/50 backdrop-blur-sm py-1 px-2 rounded">
            {captionText}
          </div>
        )}
      </div>

      {/* Thanh trượt điều khiển cảm ứng & Accessibility (Mobile & Desktop) */}
      {!isReducedMotion && (
        <div className="w-full max-w-[600px] mt-4 flex items-center gap-3 px-2">
          <span className="text-xs font-mono text-slate-400">1</span>
          <input
            type="range"
            min={1}
            max={totalFrames}
            value={currentFrame}
            onChange={handleSliderChange}
            aria-label="Scrub animation frames"
            className="w-full h-2 bg-slate-200 dark:bg-slate-700 rounded-lg appearance-none cursor-pointer accent-blue-600 focus:outline-none"
          />
          <span className="text-xs font-mono text-slate-400">{totalFrames}</span>
        </div>
      )}
    </div>
  );
};

export default VideoScrubViewer;
