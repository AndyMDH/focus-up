type ShareCardOptions = {
  companionCanvas: HTMLCanvasElement;
  title: string;
  subtitle: string;
  caption: string;
};

export async function shareCompanionCard({ companionCanvas, title, subtitle, caption }: ShareCardOptions) {
  const card = document.createElement('canvas');
  card.width = 480;
  card.height = 620;
  const ctx = card.getContext('2d');

  if (!ctx) {
    return;
  }

  ctx.fillStyle = '#eef6e5';
  ctx.fillRect(0, 0, card.width, card.height);
  ctx.strokeStyle = '#25352b';
  ctx.lineWidth = 4;
  ctx.strokeRect(10, 10, card.width - 20, card.height - 20);

  ctx.fillStyle = '#d8e7ff';
  ctx.fillRect(40, 40, card.width - 80, card.width - 80);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(companionCanvas, 60, 60, card.width - 120, card.width - 120);

  ctx.textAlign = 'center';
  ctx.fillStyle = '#25352b';
  ctx.font = '700 30px system-ui, sans-serif';
  ctx.fillText(title, card.width / 2, card.width - 40);

  ctx.font = '600 18px system-ui, sans-serif';
  ctx.fillStyle = '#64735f';
  ctx.fillText(subtitle, card.width / 2, card.width - 8);

  ctx.font = '500 17px system-ui, sans-serif';
  ctx.fillStyle = '#25352b';
  wrapText(ctx, caption, card.width / 2, card.width + 34, card.width - 100, 24);

  ctx.font = '700 16px system-ui, sans-serif';
  ctx.fillStyle = '#334f3b';
  ctx.fillText('made with Focus Up', card.width / 2, card.height - 30);

  const blob = await new Promise<Blob | null>((resolve) => card.toBlob(resolve, 'image/png'));

  if (!blob) {
    return;
  }

  const file = new File([blob], 'focus-up-companion.png', { type: 'image/png' });

  if (navigator.canShare?.({ files: [file] })) {
    try {
      await navigator.share({ files: [file], title, text: subtitle });
      return;
    } catch {
      // User cancelled or share failed — fall through to a direct download.
    }
  }

  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = 'focus-up-companion.png';
  link.click();
  URL.revokeObjectURL(url);
}

function wrapText(
  ctx: CanvasRenderingContext2D,
  text: string,
  x: number,
  y: number,
  maxWidth: number,
  lineHeight: number,
) {
  const words = text.split(' ');
  let line = '';
  let currentY = y;

  for (const word of words) {
    const testLine = line.length > 0 ? `${line} ${word}` : word;
    if (ctx.measureText(testLine).width > maxWidth && line.length > 0) {
      ctx.fillText(line, x, currentY);
      line = word;
      currentY += lineHeight;
    } else {
      line = testLine;
    }
  }

  if (line.length > 0) {
    ctx.fillText(line, x, currentY);
  }
}
