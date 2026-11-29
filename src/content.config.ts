import { defineCollection } from 'astro:content';
import { file, glob } from 'astro/loaders';
import { z } from 'astro/zod';
import { parse } from 'yaml';

const blog = defineCollection({
  loader: glob({ base: './src/content/blog', pattern: '**/*.{md,mdx}' }),
  schema: z.object({
    title: z.string(),
    description: z.string(),
    pubDate: z.coerce.date(),
    updatedDate: z.coerce.date().optional(),
    draft: z.boolean().default(false),
  }),
});

const books = defineCollection({
  // Astro stores entries sorted by key, so record each book's place in the file.
  loader: file('src/content/books.yaml', {
    parser: (text) =>
      Object.fromEntries(
        Object.entries(parse(text) as Record<string, object>).map(
          ([id, book], index) => [id, { ...book, index }],
        ),
      ),
  }),
  schema: z.object({
    title: z.string(),
    author: z.string(),
    year: z.number().int(),
    status: z.enum(['reading', 'next', 'read']),
    rating: z.union([z.number().int().min(1).max(5), z.string()]).optional(),
    post: z.string().optional(),
    cover: z.url().optional(),
    index: z.number().int(),
  }),
});

export const collections = { blog, books };
