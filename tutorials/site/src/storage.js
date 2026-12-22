import { useState } from 'react';

// Private windows may forbid storage. The page then works without remembering anything.
function read(key, fallback) {
  try {
    return JSON.parse(localStorage.getItem(key)) ?? fallback;
  } catch {
    return fallback;
  }
}

export function useStored(key, fallback) {
  const [value, setValue] = useState(() => read(key, fallback));
  const store = (next) => {
    setValue(next);
    try {
      localStorage.setItem(key, JSON.stringify(next));
    } catch { /* nothing to remember */ }
  };
  return [value, store];
}
