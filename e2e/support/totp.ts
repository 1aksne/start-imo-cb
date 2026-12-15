import { createHmac } from "node:crypto";

const STEP_SECONDS = 30;

function base32Decode(input: string): Buffer {
  const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
  let bits = "";
  for (const char of input.replace(/=+$/, "").toUpperCase()) {
    const value = alphabet.indexOf(char);
    if (value === -1) throw new Error(`Invalid base32 character: ${char}`);
    bits += value.toString(2).padStart(5, "0");
  }
  const bytes = bits.match(/.{8}/g) ?? [];
  return Buffer.from(bytes.map((byte) => parseInt(byte, 2)));
}

function codeForStep(secret: string, step: number): string {
  const counter = Buffer.alloc(8);
  counter.writeBigUInt64BE(BigInt(step));
  const hmac = createHmac("sha1", base32Decode(secret)).update(counter).digest();
  const offset = hmac[hmac.length - 1] & 0x0f;
  const binary = hmac.readUInt32BE(offset) & 0x7fffffff;
  return String(binary % 1_000_000).padStart(6, "0");
}

let lastUsedStep = -1;

/**
 * TOTP code (RFC 6238), like an authenticator app. Never returns the code of a
 * time step already used, because a code is accepted only once.
 */
export async function freshTotp(secret: string): Promise<string> {
  let step = Math.floor(Date.now() / 1000 / STEP_SECONDS);
  if (step <= lastUsedStep) {
    const waitMs = (lastUsedStep + 1) * STEP_SECONDS * 1000 - Date.now() + 500;
    await new Promise((resolve) => setTimeout(resolve, waitMs));
    step = lastUsedStep + 1;
  }
  lastUsedStep = step;
  return codeForStep(secret, step);
}
