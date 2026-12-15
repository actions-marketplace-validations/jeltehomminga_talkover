// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
  // The repo name "talkover" under the GitHub account is assumed: change both when it differs.
  site: 'https://jeltehomminga.github.io',
  base: '/talkover',
  integrations: [
    starlight({
      title: 'TalkOver',
      customCss: ['./src/styles/custom.css'],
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
