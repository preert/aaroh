/** Health payload of the backend — kept pure so it unit-tests without emulators. */
export interface HealthPayload {
  status: 'ok';
  service: string;
  /** ISO-8601 timestamp of the check. */
  checkedAt: string;
}

export function healthPayload(now: Date = new Date()): HealthPayload {
  return {
    status: 'ok',
    service: 'aaroh-functions',
    checkedAt: now.toISOString(),
  };
}
