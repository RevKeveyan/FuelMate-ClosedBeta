import * as fs from 'fs';
import * as path from 'path';

interface JestResult {
  numPassedTests?: number;
  numFailedTests?: number;
  testResults?: Array<{
    name: string;
    status: string;
    assertionResults?: Array<{ fullName: string; status: string }>;
  }>;
}

interface PlaywrightResult {
  suites?: Array<{
    title: string;
    specs?: Array<{ title: string; ok: boolean }>;
  }>;
}

const STAGE_MAP: Record<string, number> = {
  'stage-01': 1,
  'stage-02': 2,
  'stage-03': 3,
  'stage-04': 4,
  'stage-05': 5,
  'stage-06': 6,
  'stage-07': 7,
  'stage-08': 8,
  'stage-09': 9,
  'stage-10': 10,
  'stage-11': 11,
  'stage-12': 12,
  'stage-13': 13,
  'stage-14': 14,
  'stage-15': 15,
  'stage_01': 1,
  'stage_03': 3,
  'stage_09': 9,
  'stage_15': 15,
};

function readJson<T>(filePath: string): T | null {
  if (!fs.existsSync(filePath)) return null;
  return JSON.parse(fs.readFileSync(filePath, 'utf-8')) as T;
}

function stageFromName(name: string): number | null {
  for (const [key, stage] of Object.entries(STAGE_MAP)) {
    if (name.includes(key)) return stage;
  }
  if (name.includes('health')) return 0;
  return null;
}

function aggregateJest(filePath: string): Map<number, { passed: number; failed: number }> {
  const result = readJson<JestResult>(filePath);
  const stages = new Map<number, { passed: number; failed: number }>();
  if (!result?.testResults) return stages;

  for (const suite of result.testResults) {
    const stage = stageFromName(suite.name);
    if (stage == null) continue;
    const entry = stages.get(stage) ?? { passed: 0, failed: 0 };
    for (const test of suite.assertionResults ?? []) {
      if (test.status === 'passed') entry.passed += 1;
      else if (test.status === 'failed') entry.failed += 1;
    }
    stages.set(stage, entry);
  }
  return stages;
}

function aggregatePlaywright(filePath: string): Map<number, { passed: number; failed: number }> {
  const result = readJson<PlaywrightResult>(filePath);
  const stages = new Map<number, { passed: number; failed: number }>();
  if (!result?.suites) return stages;

  for (const suite of result.suites) {
    for (const spec of suite.specs ?? []) {
      const stage = stageFromName(spec.title) ?? stageFromName(suite.title);
      if (stage == null) continue;
      const entry = stages.get(stage) ?? { passed: 0, failed: 0 };
      if (spec.ok) entry.passed += 1;
      else entry.failed += 1;
      stages.set(stage, entry);
    }
  }
  return stages;
}

function mergeStages(
  ...maps: Map<number, { passed: number; failed: number }>[]
): Map<number, { passed: number; failed: number }> {
  const merged = new Map<number, { passed: number; failed: number }>();
  for (const map of maps) {
    for (const [stage, counts] of map) {
      const entry = merged.get(stage) ?? { passed: 0, failed: 0 };
      entry.passed += counts.passed;
      entry.failed += counts.failed;
      merged.set(stage, entry);
    }
  }
  return merged;
}

const root = path.resolve(__dirname, '..');
const reportsDir = path.join(root, 'reports');
const jestE2e = path.join(reportsDir, 'jest-e2e.json');
const jestUnit = path.join(reportsDir, 'jest-unit.json');
const playwright = path.join(reportsDir, 'playwright.json');
const flutter = path.join(reportsDir, 'flutter.json');

const stages = mergeStages(
  aggregateJest(jestE2e),
  aggregateJest(jestUnit),
  aggregatePlaywright(playwright),
  aggregateJest(flutter),
);

const lines: string[] = ['# FuelMate Stage Gate Report', ''];
const jsonReport: Array<{
  stage: number;
  testsPassed: number;
  testsFailed: number;
  decision: string;
}> = [];

const allStages = [...stages.keys()].sort((a, b) => a - b);
for (const stage of allStages) {
  const { passed, failed } = stages.get(stage)!;
  const decision = failed === 0 ? 'continue' : 'fix_required';
  lines.push(`Stage: ${stage}`);
  lines.push(`Tests passed: ${passed}`);
  lines.push(`Tests failed: ${failed}`);
  lines.push(`Decision: ${decision}`);
  lines.push('');
  jsonReport.push({ stage, testsPassed: passed, testsFailed: failed, decision });
}

if (!fs.existsSync(reportsDir)) fs.mkdirSync(reportsDir, { recursive: true });
const mdPath = path.join(reportsDir, 'stage-gate-report.md');
const jsonPath = path.join(reportsDir, 'stage-gate-report.json');
fs.writeFileSync(mdPath, lines.join('\n'));
fs.writeFileSync(jsonPath, JSON.stringify(jsonReport, null, 2));
console.log(lines.join('\n'));
console.log(`\nReport written to ${mdPath}`);
