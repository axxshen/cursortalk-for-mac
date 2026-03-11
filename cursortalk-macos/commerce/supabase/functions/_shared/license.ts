const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

export function canonicalEmail(value?: string | null) {
  if (!value) {
    return null;
  }
  return value.trim().toLowerCase();
}

export function generateLicenseKey() {
  const bytes = crypto.getRandomValues(new Uint8Array(16));
  const chars = Array.from(bytes, (value) => alphabet[value % alphabet.length]).join("").slice(0, 16);
  const groups = [];
  for (let index = 0; index < chars.length; index += 4) {
    groups.push(chars.slice(index, index + 4));
  }
  return `CT-${groups.join("-")}`;
}
