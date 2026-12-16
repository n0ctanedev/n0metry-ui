import { defineCollection } from 'astro:content';

import {
  docsLoader,
  i18nLoader,
} from '@astrojs/starlight/loaders';

import {
  docsSchema,
  i18nSchema,
} from '@astrojs/starlight/schema';

import { topicSchema } from 'starlight-sidebar-topics/schema';
import { n0ctTagsSchema } from '@n0ctanedev/starlight-n0ct';
import { docsVersionsLoader } from 'starlight-versions/loader';

export const collections = {
  docs: defineCollection({
    loader: docsLoader(),
    schema: docsSchema({
      extend: () => topicSchema.merge(n0ctTagsSchema),
    }),
  }),

  i18n: defineCollection({
    loader: i18nLoader(),
    schema: i18nSchema(),
  }),

  // Required by starlight-versions whenever versioning is enabled.
  versions: defineCollection({
    loader: docsVersionsLoader(),
  }),
};
