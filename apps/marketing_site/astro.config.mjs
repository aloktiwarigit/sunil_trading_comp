import { defineConfig } from 'astro/config';

// Astro config for the demo furniture marketing site.
// Per M5.1: pure static HTML+CSS output, <100KB bundle.
// Deployed to Firebase Hosting for the configured demo shop.
export default defineConfig({
  site: process.env.SITE_URL ?? 'https://aarav-living-furniture.yugmalabs.ai',
  output: 'static',
  build: {
    // Inline small CSS to reduce requests.
    inlineStylesheets: 'auto',
  },
});
