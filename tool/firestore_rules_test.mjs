// Kiểm thử firestore.rules trên emulator cục bộ (project giả demo-orbit):
//   firebase emulators:exec --project demo-orbit --only firestore "node tool/firestore_rules_test.mjs"
const projectId = 'demo-orbit';
const emulatorHost = process.env.FIRESTORE_EMULATOR_HOST;
if (!emulatorHost) {
  console.error('Chỉ chạy qua `firebase emulators:exec`, không chạy trên Firebase thật.');
  process.exit(1);
}
const database = `projects/${projectId}/databases/(default)/documents`;
const baseUrl = `http://${emulatorHost}/v1/${database}`;

const encodeSegment = (value) => Buffer.from(JSON.stringify(value)).toString('base64url');

/** Token không ký, chỉ emulator chấp nhận. */
const fakeToken = (uid) => {
  const payload = {
    sub: uid,
    user_id: uid,
    iss: `https://securetoken.google.com/${projectId}`,
    aud: projectId,
    iat: 1,
    auth_time: 1,
    exp: 9999999999,
    firebase: { sign_in_provider: 'custom', identities: {} },
  };
  return `${encodeSegment({ alg: 'none', typ: 'JWT' })}.${encodeSegment(payload)}.`;
};

const headersFor = (uid) => ({
  'content-type': 'application/json',
  ...(uid ? { authorization: `Bearer ${fakeToken(uid)}` } : {}),
});

const encodeValue = (value) => {
  if (typeof value === 'boolean') return { booleanValue: value };
  if (value instanceof Date) return { timestampValue: value.toISOString() };
  if (Number.isInteger(value)) return { integerValue: String(value) };
  if (typeof value === 'number') return { doubleValue: value };
  return { stringValue: value };
};

const setDoc = (path, data) => ({
  update: {
    name: `${database}/${path}`,
    fields: Object.fromEntries(
      Object.entries(data).map(([key, value]) => [key, encodeValue(value)]),
    ),
  },
});

const increment = (path, fieldPath, amount) => ({
  transform: {
    document: `${database}/${path}`,
    fieldTransforms: [{ fieldPath, increment: { integerValue: String(amount) } }],
  },
});

const commitWrites = async (uid, writes) => {
  const response = await fetch(`${baseUrl}:commit`, {
    method: 'POST',
    headers: headersFor(uid),
    body: JSON.stringify({ writes }),
  });
  return response.status;
};

const readDoc = async (uid, path) => {
  const response = await fetch(`${baseUrl}/${path}`, { headers: headersFor(uid) });
  return [response.status, await response.json()];
};

let failureCount = 0;
const expectEqual = (name, actual, expected) => {
  const isPassed = actual === expected;
  if (!isPassed) failureCount += 1;
  console.log(isPassed ? 'PASS' : 'FAIL', name, isPassed ? '' : `(${actual}, cần ${expected})`);
};

const expense = { type: 'expense', amount: 100, walletId: 'w', monthKey: '2026-12' };
const transactions = 'users/a/transactions/';

expectEqual('owner tạo ví', await commitWrites('a', [setDoc('users/a/wallets/w', { balance: 1000 })]), 200);
expectEqual('người khác đọc ví', (await readDoc('b', 'users/a/wallets/w'))[0], 403);
expectEqual('chưa đăng nhập đọc ví', (await readDoc(null, 'users/a/wallets/w'))[0], 403);
expectEqual('người khác ghi giao dịch', await commitWrites('b', [setDoc(transactions + 'x', expense)]), 403);
expectEqual('giao dịch hợp lệ', await commitWrites('a', [setDoc(transactions + '1', expense)]), 200);
expectEqual('số tiền âm', await commitWrites('a', [setDoc(transactions + '2', { ...expense, amount: -1 })]), 403);
expectEqual('số thực', await commitWrites('a', [setDoc(transactions + '2', { ...expense, amount: 1.5 })]), 403);
expectEqual('rút tiết kiệm', await commitWrites('a', [setDoc(transactions + '3', { ...expense, type: 'saving', isWithdrawal: true })]), 200);
expectEqual('isWithdrawal sai kiểu', await commitWrites('a', [setDoc(transactions + '4', { ...expense, type: 'saving', isWithdrawal: 'yes' })]), 403);

const recurring = { ...expense, recurringId: 'r' };
const recurringPath = `${transactions}r_2026-12-01`;
const firstDevice = new Date('2026-12-01T01:00:00Z');
const secondDevice = new Date('2026-12-01T02:00:00Z');
expectEqual('kỳ định kỳ, máy 1', await commitWrites('a', [setDoc(recurringPath, { ...recurring, createdAt: firstDevice }), increment('users/a/wallets/w', 'balance', -100)]), 200);
expectEqual('cùng kỳ, máy 2 bị từ chối', await commitWrites('a', [setDoc(recurringPath, { ...recurring, createdAt: secondDevice }), increment('users/a/wallets/w', 'balance', -100)]), 403);
expectEqual('số dư chỉ trừ một lần', (await readDoc('a', 'users/a/wallets/w'))[1].fields.balance.integerValue, '900');
expectEqual('người dùng sửa khoản định kỳ', await commitWrites('a', [setDoc(recurringPath, { ...recurring, amount: 200, createdAt: firstDevice })]), 200);
expectEqual('xóa giao dịch', await commitWrites('a', [{ delete: `${database}/${recurringPath}` }]), 200);
expectEqual('ghi recurring', await commitWrites('a', [setDoc('users/a/recurring/r', { amount: 1 })]), 200);
expectEqual('collection lạ', await commitWrites('a', [setDoc('users/a/other/r', { amount: 1 })]), 403);

console.log(failureCount ? `${failureCount} lỗi` : 'Tất cả đạt');
process.exit(failureCount ? 1 : 0);
