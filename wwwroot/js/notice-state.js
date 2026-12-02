(() => {
    'use strict';
    const ui = window.EduConnect;
    if (!document.querySelector('[name="__RequestVerificationToken"]') || !ui) return;
    const headers = { 'X-Requested-With': 'XMLHttpRequest' };
    let visit = '', syncing = false, again = false, snapshot;
    const observed = new WeakSet(), opened = new Set();
    function section() {
        const path = location.pathname.toLowerCase();
        if (path.startsWith('/ketnoi/')) return 'connections';
        if (path.startsWith('/hoctap/')) return 'classes';
        if (path.startsWith('/quantri/baocaovipham/')) return 'reports';
        if (path.startsWith('/nhucau/nhucau/')) return 'needs';
        if (path.startsWith('/taikhoan/hoso') || path.startsWith('/nhucau/hosogiasu/sua') || path.includes('/lienketphuhuynh') || path.startsWith('/danhgia/doitac/cuatoi')) return 'account';
        return '';
    }
    async function post(action, values) {
        if (!Array.isArray(values) && values.ids?.length > 500) {
            let result;
            for (let offset = 0; offset < values.ids.length; offset += 500)
                result = await post(action, { ...values, ids: values.ids.slice(offset, offset + 500) });
            return result;
        }
        const data = new URLSearchParams();
        for (const [key, value] of Array.isArray(values) ? values : Object.entries(values)) {
            for (const item of Array.isArray(value) ? value : [value]) data.append(key, item);
        }
        data.set('__RequestVerificationToken', document.querySelector('[name="__RequestVerificationToken"]').value);
        const response = await fetch('/Home/' + action, { method: 'POST', headers, body: data });
        if (!response.ok) throw new Error('Không cập nhật được trạng thái thông báo.');
        return response.json();
    }
    async function read(node, kind) {
        const id = node.dataset.noticeTarget;
        const key = kind + ':' + id + ':' + location.pathname + location.search;
        if (!id || opened.has(key) || !snapshot) return;
        opened.add(key);
        try {
            await post('DocDoiTuong', { loai: kind, id, denLuc: snapshot.asOf, ids: snapshot.ids });
            node.classList.remove('has-new-update', 'has-unread-update');
            node.querySelector(':scope > .content-update-label')?.remove();
            ui.refreshLive?.();
        } catch { opened.delete(key); }
    }
    const observer = new IntersectionObserver(entries => {
        for (const entry of entries) if (entry.isIntersecting) read(entry.target, entry.target.dataset.noticeRead);
    }, { threshold: .25 });
    async function sync() {
        if (syncing) { again = true; return; }
        syncing = true;
        try {
            const response = await fetch('/Home/ChuaDoc', { headers, cache: 'no-store' });
            if (!response.ok) return;
            snapshot = await response.json();
            const route = location.pathname + location.search;
            if (visit !== route) {
                const group = section();
                if (group) await post('XemMuc', { muc: group, denLuc: snapshot.asOf, ids: snapshot.ids });
                visit = route;
                if (group) ui.refreshLive?.();
            }
            const nodes = [...document.querySelectorAll('[data-notice-target]')];
            const ids = [...new Set(nodes.map(node => node.dataset.noticeTarget).filter(Boolean))].slice(0, 100);
            if (ids.length) {
                const values = ids.map(id => ['ids', id]);
                const states = new Map((await post('TrangThaiCapNhat', values)).map(state => [state.id.toLowerCase(), state]));
                for (const node of nodes) {
                    if (node.hidden || node.dataset.noticeDetail) continue;
                    const state = states.get(node.dataset.noticeTarget.toLowerCase());
                    node.classList.toggle('has-new-update', !!state?.moi);
                    node.classList.toggle('has-unread-update', !!state && !state.moi);
                    let label = node.querySelector(':scope > .content-update-label');
                    if (!state) { label?.remove(); continue; }
                    if (!label) { label = document.createElement('span'); label.className = 'content-update-label'; node.prepend(label); }
                    label.textContent = state.moi ? 'Mới' : 'Chưa đọc';
                }
            }
            for (const node of document.querySelectorAll('[data-notice-detail]')) await read(node, node.dataset.noticeDetail);
            for (const node of document.querySelectorAll('[data-notice-read]')) {
                if (!observed.has(node)) { observed.add(node); observer.observe(node); }
            }
        } catch { /* Trạng thái sẽ được lấy lại ở lượt cập nhật tiếp theo. */ }
        finally { syncing = false; if (again) { again = false; setTimeout(sync, 100); } }
    }
    ui.refreshNoticeStates = sync;
    const original = ui.init;
    ui.init = function (root) { original?.(root); sync(); };
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', sync, { once: true });
    else sync();
})();
