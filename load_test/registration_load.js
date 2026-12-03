// k6 load test for the registration entry point (phone-check).
// It backs the approach in Part 3: ramp load in steps and watch where
// latency bends, instead of firing one huge spike and guessing.
//
//   python tooling/Library/registration_stub.py &    # or any real environment
//   k6 run -e BASE_URL=http://127.0.0.1:5055 load_test/registration_load.js
//
// Thresholds make the run fail in CI when the SLO is broken, so a slow
// build cannot be merged quietly.
import http from 'k6/http';
import { check } from 'k6';
import { Trend } from 'k6/metrics';

const BASE_URL = __ENV.BASE_URL || 'http://127.0.0.1:5055';
const phoneCheckLatency = new Trend('phone_check_latency', true);

export const options = {
  scenarios: {
    step_load: {
      executor: 'ramping-arrival-rate',   // fixed request rate, so a slow server cannot hide by slowing the clients
      startRate: 10,
      timeUnit: '1s',
      preAllocatedVUs: 50,
      maxVUs: 200,
      stages: [
        { target: 20, duration: __ENV.STEP || '30s' },
        { target: 50, duration: __ENV.STEP || '30s' },
        { target: 100, duration: __ENV.STEP || '30s' },
        { target: 0, duration: '5s' },
      ],
    },
  },
  thresholds: {
    http_req_failed: ['rate<0.01'],                 // < 1% errors
    phone_check_latency: ['p(95)<500', 'p(99)<1000'], // ms
  },
};

function randomThaiMobile() {
  const prefix = ['06', '08', '09'][Math.floor(Math.random() * 3)];
  return prefix + String(Math.floor(Math.random() * 1e8)).padStart(8, '0');
}

export default function () {
  const res = http.post(
    `${BASE_URL}/api/phone-check`,
    JSON.stringify({ phone_number: randomThaiMobile() }),
    { headers: { 'Content-Type': 'application/json' }, tags: { endpoint: 'phone-check' } },
  );
  phoneCheckLatency.add(res.timings.duration);
  check(res, {
    'status is 200 or 429': (r) => r.status === 200 || r.status === 429,
    'has service_code': (r) => !!r.json('service_code'),
  });
}
