// @ts-check
import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

// https://astro.build/config
export default defineConfig({
  site: 'https://teslitsky.info',
  // Matches vercel.json and the canonical URLs in Base.astro.
  trailingSlash: 'never',
  integrations: [sitemap()],
  // Book covers: remote images get downloaded and resized at build time.
  image: { remotePatterns: [{ protocol: 'https' }] },
});
