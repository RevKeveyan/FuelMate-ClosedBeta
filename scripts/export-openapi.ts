import { writeFileSync, mkdirSync } from 'fs';
import { join } from 'path';

async function exportOpenApi() {
  const baseUrl = process.env.API_URL ?? 'http://localhost:3000';
  const response = await fetch(`${baseUrl}/api/docs-json`);
  if (!response.ok) {
    throw new Error(`Failed to fetch OpenAPI spec: ${response.status}`);
  }
  const spec = await response.json();
  const outDir = join(__dirname, '..', 'packages', 'contracts');
  mkdirSync(outDir, { recursive: true });
  const outPath = join(outDir, 'openapi.json');
  writeFileSync(outPath, JSON.stringify(spec, null, 2));
  console.log(`OpenAPI spec exported to ${outPath}`);
}

exportOpenApi().catch((err) => {
  console.error(err);
  process.exit(1);
});
