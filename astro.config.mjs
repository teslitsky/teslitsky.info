// @ts-check
import { defineConfig } from 'astro/config';

// https://astro.build/config
export default defineConfig({
  site: 'https://teslitsky.info',
  // Book covers: remote images get downloaded and resized at build time.
  image: { remotePatterns: [{ protocol: 'https' }] },
});
