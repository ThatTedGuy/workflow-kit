// Sample TypeScript file for the code check tests.
import { thing } from "./thing";

export function parseItems(raw: string): string[] {
  const parts = raw.split(",");
  const quote = 'it\'s { here';
  const note = `template { ${parts.length} }`;
  const out = parts.map((p) => {
    return p.trim();
  });
  return out.concat([note, quote]);
}

export const shortOne = (a: number): number => {
  return a + 1;
};

describe("parseItems", () => {
  it("splits", () => {
    expect(parseItems("a,b")).toEqual(["a", "b"]);
  });
});

class Box {
  open(): void {
    this.isOpen = true;
  }
}
