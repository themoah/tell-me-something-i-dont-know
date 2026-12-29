import { test } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';

const html = fs.readFileSync(new URL('../site/2026/index.html', import.meta.url), 'utf-8');

test('wrapped page has six slides in static HTML, each with the site URL', () => {
    const slides = html.match(/<section class="slide"[\s\S]*?<\/section>/g) ?? [];
    assert.equal(slides.length, 6);
    for (const s of slides) assert.ok(s.includes('tellmesomethingidontknow.fyi/2026'));
});

test('each slide carries its own frozen numbers', () => {
    const expected: Record<string, string[]> = {
        s1: ['288', '866'], s2: ['98 answers', '55 models'], s3: ['47%', '6%', '2025', '2026', 'Octopuses'],
        s4: ['Delve', '0 of 866', '63%'], s5: ['Three times', '7 letters', 'We only use 10% of our'], s6: ['288', 'Boquila', 'Tibetans', 'Colorado'],
    };
    for (const [id, strings] of Object.entries(expected)) {
        const slide = html.match(new RegExp(`<section class="slide" id="${id}"[\\s\\S]*?</section>`))?.[0] ?? '';
        const text = slide.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ');
        for (const s of strings) assert.ok(text.includes(s), `${id}: ${s}`);
    }
});

test('wrapped page points previews at its own image', () => {
    const base = 'https://tellmesomethingidontknow.fyi/2026/';
    assert.ok(html.includes(`<link rel="canonical" href="${base}">`));
    assert.ok(html.includes(`<meta property="og:image" content="${base}og.png">`));
    assert.ok(html.includes(`<meta name="twitter:image" content="${base}og.png">`));
});
