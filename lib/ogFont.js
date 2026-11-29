import { readFile } from 'node:fs/promises';
import { join } from 'node:path';

// The font for every next/og image. next/og shipped Noto Sans as its default
// until Next.js 15 switched it to Geist, which leaves a visible extra gap before
// the last word of a line on these cards. See assets/fonts/NOTICE.md.
export async function ogFonts() {
  const data = await readFile(join(process.cwd(), 'assets/fonts/noto-sans-v27-latin-regular.ttf'));
  return [{ name: 'Noto Sans', data, weight: 400, style: 'normal' }];
}
