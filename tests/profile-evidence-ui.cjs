const assert = require('node:assert/strict');
const fs = require('node:fs');
const { chromium } = require('playwright');

const degreeId = '11111111-1111-1111-1111-111111111111';
const experienceId = '22222222-2222-2222-2222-222222222222';
const image = {
    name: 'minh-chung-moi.png', mimeType: 'image/png',
    buffer: Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/nD8AAAAASUVORK5CYII=', 'base64')
};
const evidence = (field, id) => `<div data-evidence-for="${field}">
    <div class="profile-evidence-upload" data-current-evidence="${id}">
        <input type="hidden" name="MinhChung${field}Id" value="${id}">
        <label>Minh chứng ${field}<span class="evidence-file-control">
            <input type="file" name="Tep${field}"><span data-evidence-filename>Chưa chọn tệp mới</span>
        </span></label>
        <div class="profile-evidence-current" data-saved-evidence>
            <a href="#">minh-chung-da-luu.png</a>
            <button type="button" data-remove-saved-evidence aria-label="Bỏ tệp đã lưu">×</button>
        </div>
        <div class="profile-evidence-removed" data-removed-evidence hidden role="status">
            <span>Đã bỏ chọn tệp.</span><button type="button" data-restore-saved-evidence>Hoàn tác</button>
        </div>
    </div>
</div>`;

async function load(page, { shared = false, locked = false } = {}) {
    await page.setContent(`<form method="post" data-tutor-profile data-profile-locked="${locked}">
        ${locked ? '' : '<button type="button" data-edit-profile>Chỉnh sửa hồ sơ</button>'}
        <fieldset class="profile-edit-fields" disabled>
            <input name="HoTen" value="Nguyễn Văn An">
            <select name="TrinhDo"><option>Đại học</option></select>
            <select name="KinhNghiem"><option>1–3 năm</option><option>Chưa có</option></select>
            ${evidence('TrinhDo', degreeId)}${evidence('KinhNghiem', shared ? degreeId : experienceId)}
            <label>Tệp bổ sung<input type="file" name="Files" multiple></label>
            <button type="button" data-clear-all-evidence hidden>Bỏ chọn tất cả</button>
        </fieldset>
    </form>`);
    for (const path of ['wwwroot/css/app.css', 'wwwroot/css/profile.css', 'wwwroot/css/classroom.css'])
        await page.addStyleTag({ content: fs.readFileSync(path, 'utf8') });
    await page.addScriptTag({ content: fs.readFileSync('wwwroot/js/forms.js', 'utf8') });
    await page.evaluate(() => {
        window.EduConnect.init = (root = document) => {
            window.EduConnect.initFilePickers(root);
            window.EduConnect.markRequired(root);
        };
        window.EduConnect.init();
    });
    await page.addScriptTag({ content: fs.readFileSync('wwwroot/js/tutor-profile.js', 'utf8') });
    if (!locked) await page.locator('[data-edit-profile]').click();
}

const removedIds = page => page.locator('form').evaluate(form => new FormData(form).getAll('XoaTepIds'));

(async () => {
    const browser = await chromium.launch({ channel: 'msedge', headless: true });
    try {
        for (const viewport of [{ width: 1280, height: 900 }, { width: 390, height: 844 }]) {
            const page = await browser.newPage({ viewport });
            const errors = [];
            page.on('pageerror', error => errors.push(error.message));
            await load(page);
            const degree = page.locator('[data-evidence-for="TrinhDo"]');
            const picker = degree.locator('input[type="file"]');
            await degree.locator('[data-remove-saved-evidence]').click();
            assert.equal(await degree.locator('[data-saved-evidence]').isVisible(), false,
                'Bấm × phải ẩn minh chứng đã bỏ chọn');
            assert.equal(await degree.locator('[data-removed-evidence]').isVisible(), true);
            assert.equal(await degree.locator('input[type="hidden"]').inputValue(), '');
            assert.deepEqual(await removedIds(page), [degreeId]);
            assert.ok(await picker.evaluate(input => input.required));
            const validation = await page.locator('form').evaluate(form => EduConnect.validateForm(form));
            assert.ok(validation.TepTrinhDo, 'Minh chứng bắt buộc vẫn phải được kiểm tra khi lưu');

            await degree.locator('[data-restore-saved-evidence]').click();
            assert.ok(await degree.locator('[data-saved-evidence]').isVisible());
            assert.equal(await degree.locator('[data-removed-evidence]').isVisible(), false);
            assert.equal(await degree.locator('input[type="hidden"]').inputValue(), degreeId);
            assert.deepEqual(await removedIds(page), []);

            await picker.setInputFiles(image);
            assert.equal(await degree.locator('[data-saved-evidence]').isVisible(), false);
            assert.deepEqual(await removedIds(page), [degreeId]);
            await degree.locator('.upload-selection button').click();
            assert.equal(await picker.evaluate(input => input.files.length), 0);
            assert.ok(await degree.locator('[data-saved-evidence]').isVisible(), 'Hủy tệp thay thế phải giữ lại tệp cũ');
            assert.deepEqual(await removedIds(page), []);

            await degree.locator('[data-remove-saved-evidence]').click();
            await picker.setInputFiles(image);
            await degree.locator('.upload-selection button').click();
            assert.equal(await degree.locator('[data-saved-evidence]').isVisible(), false,
                'Hủy tệp mới không được khôi phục tệp cũ đã chủ động bỏ');
            assert.ok(await degree.locator('[data-removed-evidence]').isVisible());
            assert.deepEqual(await removedIds(page), [degreeId]);

            await picker.setInputFiles(image);
            await page.locator('input[name="TepKinhNghiem"]').setInputFiles(image);
            await page.locator('input[name="Files"]').setInputFiles([image, { ...image, name: 'bo-sung.png' }]);
            await page.locator('[data-clear-all-evidence]').click();
            assert.deepEqual(await page.locator('input[type="file"]').evaluateAll(inputs => inputs.map(input => input.files.length)), [0, 0, 0]);
            assert.equal(await page.locator('.upload-selected-file').count(), 0);
            assert.equal(await page.locator('[data-clear-all-evidence]').isVisible(), false);
            assert.deepEqual(await removedIds(page), [degreeId]);

            await page.locator('[name="KinhNghiem"]').selectOption({ label: 'Chưa có' });
            assert.equal(await page.locator('[name="TepKinhNghiem"]').isEnabled(), false);
            assert.equal(await page.locator('[name="TepKinhNghiem"]').evaluate(input => input.required), false);
            assert.deepEqual(errors, []);
            await page.close();
            console.log(`PASS bỏ tệp, hoàn tác, thay thế, bỏ tất cả và kiểm tra minh chứng (${viewport.width}px)`);
        }

        const shared = await browser.newPage();
        await load(shared, { shared: true });
        await shared.locator('[data-evidence-for="TrinhDo"] [data-remove-saved-evidence]').click();
        assert.deepEqual(await removedIds(shared), [], 'Không xóa tệp đang được mục khác sử dụng');
        await shared.locator('[data-evidence-for="KinhNghiem"] [data-remove-saved-evidence]').click();
        assert.deepEqual(await removedIds(shared), [degreeId]);
        await shared.close();
        console.log('PASS giữ đúng tệp minh chứng dùng chung');

        const locked = await browser.newPage();
        await load(locked, { locked: true });
        assert.equal(await locked.locator('[data-edit-profile]').count(), 0);
        assert.equal(await locked.locator('[data-remove-saved-evidence]').first().isVisible(), false);
        assert.deepEqual(await removedIds(locked), []);
        await locked.close();
        console.log('PASS hồ sơ chỉ xem không cho bỏ tệp');
    } finally {
        await browser.close();
    }
})().catch(error => { console.error(error); process.exitCode = 1; });
