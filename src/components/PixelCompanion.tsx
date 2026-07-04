import { forwardRef, useEffect, useImperativeHandle, useRef } from 'react';
import type { Equipped, Palette } from '../types';

type Px = (x: number, y: number, width: number, height: number, color: string) => void;

type PixelCompanionProps = {
  stageIndex: number;
  equipped: Equipped;
  palette: Palette;
};

export const PixelCompanion = forwardRef<HTMLCanvasElement, PixelCompanionProps>(function PixelCompanion(
  { stageIndex, equipped, palette },
  ref,
) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  useImperativeHandle(ref, () => canvasRef.current as HTMLCanvasElement, []);

  useEffect(() => {
    const canvas = canvasRef.current;

    if (!canvas) {
      return;
    }

    const context = canvas.getContext('2d');

    if (!context) {
      return;
    }

    drawCompanion(context, stageIndex, equipped, palette);
  }, [equipped, stageIndex, palette]);

  return <canvas ref={canvasRef} width="320" height="320" role="img" aria-label="Pixel focus companion" />;
});

function drawCompanion(context: CanvasRenderingContext2D, stageIndex: number, equipped: Equipped, palette: Palette) {
  const px: Px = (x, y, width, height, color) => {
    context.fillStyle = color;
    context.fillRect(x * 10, y * 10, width * 10, height * 10);
  };

  context.clearRect(0, 0, 320, 320);
  context.imageSmoothingEnabled = false;

  px(4, 25, 24, 2, '#8fbc6b');
  px(7, 27, 18, 1, '#597d45');
  px(5, 8, 1, 1, '#f4c95d');
  px(27, 10, 1, 1, '#f4c95d');
  px(24, 5, 1, 1, '#fff2b5');
  px(9, 4, 1, 1, '#fff2b5');

  drawBodyCape(context, equipped.body);

  if (stageIndex === 0) {
    drawSprout(px);
  } else if (stageIndex === 1) {
    drawScout(px);
  } else if (stageIndex === 2) {
    drawMage(px);
  } else {
    drawGuardian(px, palette);
  }

  drawNeck(px, equipped.neck);
  drawHead(px, equipped.head);
  drawAccessory(px, equipped.accessory, stageIndex);
}

function drawSprout(px: Px) {
  px(12, 15, 8, 9, '#b9dc93');
  px(11, 17, 10, 5, '#d7efb3');
  px(13, 13, 6, 4, '#fff1c7');
  px(11, 14, 2, 2, '#9ac878');
  px(19, 14, 2, 2, '#9ac878');
  px(14, 11, 2, 3, '#72af58');
  px(16, 10, 4, 2, '#72af58');
  px(14, 15, 1, 1, '#263328');
  px(18, 15, 1, 1, '#263328');
  px(15, 18, 3, 1, '#d87b7b');
  px(10, 22, 3, 2, '#80aa5d');
  px(19, 22, 3, 2, '#80aa5d');
}

function drawScout(px: Px) {
  px(10, 15, 12, 10, '#84b96f');
  px(12, 13, 8, 3, '#cbe7a4');
  px(10, 9, 12, 7, '#fff1c7');
  px(8, 11, 2, 3, '#8bc477');
  px(22, 11, 2, 3, '#8bc477');
  px(12, 17, 8, 7, '#e6d38b');
  px(13, 11, 1, 1, '#25352b');
  px(18, 11, 1, 1, '#25352b');
  px(15, 14, 2, 1, '#d77f74');
  px(8, 22, 4, 3, '#587f45');
  px(20, 22, 4, 3, '#587f45');
}

function drawMage(px: Px) {
  px(9, 14, 14, 11, '#5c9364');
  px(11, 16, 10, 9, '#5268a7');
  px(8, 8, 16, 8, '#fff0c1');
  px(6, 10, 3, 4, '#8fc777');
  px(23, 10, 3, 4, '#8fc777');
  px(11, 12, 1, 1, '#25352b');
  px(20, 12, 1, 1, '#25352b');
  px(15, 15, 3, 1, '#d77f74');
  px(12, 18, 8, 2, '#f3bd45');
  px(7, 23, 5, 3, '#35533c');
  px(20, 23, 5, 3, '#35533c');
}

function drawGuardian(px: Px, palette: Palette) {
  px(7, 14, 18, 12, palette.primary);
  px(10, 15, 12, 11, palette.secondary);
  px(7, 7, 18, 9, '#fff0c1');
  px(5, 9, 3, 5, '#8fc777');
  px(24, 9, 3, 5, '#8fc777');
  px(10, 10, 3, 2, palette.accent);
  px(19, 10, 3, 2, palette.accent);
  px(11, 12, 1, 1, '#25352b');
  px(20, 12, 1, 1, '#25352b');
  px(15, 15, 3, 1, '#d77f74');
  px(11, 18, 10, 2, palette.accent);
  px(6, 24, 6, 3, palette.shadow);
  px(20, 24, 6, 3, palette.shadow);
}

function drawBodyCape(context: CanvasRenderingContext2D, bodyItem: string | null) {
  const px: Px = (x, y, width, height, color) => {
    context.fillStyle = color;
    context.fillRect(x * 10, y * 10, width * 10, height * 10);
  };

  if (bodyItem === 'leaf-cape') {
    px(8, 14, 16, 12, '#4d8659');
    px(7, 18, 18, 7, '#5c9f68');
    px(13, 16, 6, 2, '#bedb76');
  }

  if (bodyItem === 'moon-cloak') {
    px(7, 13, 18, 13, '#3e4e87');
    px(6, 18, 20, 8, '#5268a7');
    px(22, 15, 2, 2, '#d8e7ff');
    px(10, 20, 1, 1, '#d8e7ff');
  }
}

function drawHead(px: Px, headItem: string | null) {
  if (headItem === 'mushroom-cap') {
    px(8, 6, 16, 3, '#d85d4f');
    px(10, 4, 12, 3, '#d85d4f');
    px(12, 5, 2, 1, '#fff2cf');
    px(18, 5, 2, 1, '#fff2cf');
    px(15, 7, 2, 1, '#fff2cf');
  }

  if (headItem === 'flower-crown') {
    px(8, 7, 16, 1, '#78b85a');
    px(9, 6, 2, 2, '#f6c0d5');
    px(14, 5, 2, 2, '#f3bd45');
    px(20, 6, 2, 2, '#f6c0d5');
  }
}

function drawNeck(px: Px, neckItem: string | null) {
  if (neckItem === 'field-scarf') {
    px(11, 15, 10, 2, '#d9a94f');
    px(19, 17, 2, 3, '#b98239');
  }

  if (neckItem === 'berry-scarf') {
    px(10, 15, 12, 2, '#c84f5f');
    px(19, 17, 3, 4, '#a73d50');
    px(12, 15, 1, 1, '#ffd6c9');
  }
}

function drawAccessory(px: Px, accessoryItem: string | null, stageIndex: number) {
  if (accessoryItem === 'acorn-satchel') {
    px(20, 18, 5, 5, '#9b6437');
    px(21, 17, 3, 1, '#f1c978');
    px(22, 20, 1, 1, '#f1c978');
  }

  if (accessoryItem === 'star-wand') {
    const handY = stageIndex === 0 ? 18 : 16;
    px(24, handY, 1, 8, '#8b6238');
    px(23, handY - 1, 3, 1, '#f3bd45');
    px(24, handY - 2, 1, 3, '#f3bd45');
    px(24, handY - 1, 1, 1, '#fff1a8');
  }
}
