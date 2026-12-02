const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

module.exports = async function confirmEmail(client, base, email) {
    const mailbox = path.resolve(process.env.AUTH_TEST_MAILBOX || '.local-mail');
    const messages = fs.readdirSync(mailbox).filter(file => file.endsWith('.json'))
        .map(file => JSON.parse(fs.readFileSync(path.join(mailbox, file), 'utf8')))
        .filter(message => message.Email === email && message.TieuDe === 'Xác minh email EduConnect');
    assert.equal(messages.length, 1, 'Registration must send exactly one verification email.');
    const link = new URL(messages[0].LienKet);
    assert.equal(link.origin, new URL(base).origin);
    const page = await client.get(link.href);
    assert.equal(page.status(), 200);
    const token = (await page.text()).match(/name="__RequestVerificationToken"[^>]*value="([^"]+)"/);
    assert.ok(token, 'Verification form must have an antiforgery token.');
    const response = await client.post(base + '/TaiKhoan/XacMinhEmail', {
        form: { Id: link.searchParams.get('id'), Ma: link.searchParams.get('ma'), __RequestVerificationToken: token[1] },
        maxRedirects: 0
    });
    assert.equal(response.status(), 302);
};
