// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
  // The repo name "talkover" is assumed. When it differs, change site and base here, base in
  // scripts/check-a11y.mjs, and the /talkover/ links in src/content/docs.
  site: 'https://jeltehomminga.github.io',
  base: '/talkover',
  integrations: [
    starlight({
      title: 'TalkOver',
      components: { Search: './src/components/Search.astro' },
      // Wrapped code needs no sideways scrolling, which a keyboard cannot reach in a plain <pre>.
      expressiveCode: { defaultProps: { wrap: true } },
      description: 'Drives VoiceOver in the iOS Simulator and prints what it says, as JSON lines.',
      sidebar: [
        { slug: 'quick-start' },
        { slug: 'how-it-works' },
        { slug: 'json-output' },
        {
          label: 'Recipes',
          items: [
            { slug: 'recipes/react-native' },
            { slug: 'recipes/swiftui' },
            { slug: 'recipes/uikit' },
            { slug: 'recipes/ai-agent' },
          ],
        },
        { slug: 'en-301-549' },
        { slug: 'limits' },
        { slug: 'faq' },
        { slug: 'accessibility' },
      ],
    }),
  ],
});
