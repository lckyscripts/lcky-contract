import { reactive, computed } from 'vue';
import { post } from '../composables/useNui';
import { toast, clearToasts } from '../composables/useToast';

export const board = reactive({
    open: false,
    L: {},
    cfg: { maxDuration: 72, defaultDuration: 24, limits: {} },
    types: [],
    tab: 'all',
    jobs: { all: [], mine: [] },
    loading: { all: false, mine: false },
    query: '',
    type: 'all',
});

export const modal = reactive({ open: false, component: null, props: {} });

/* ---------- i18n ---------- */

export function t(key, ...args) {
    let value = board.L[key];
    if (typeof value !== 'string') value = key;
    for (const arg of args) value = value.replace('%s', String(arg));
    return value;
}

/* ---------- Formatting ---------- */

export function formatMoney(value) {
    return t('currency_symbol') + new Intl.NumberFormat('en-US').format(Math.round(Number(value) || 0));
}

export function formatDateTime(value) {
    const date = parseDate(value);
    if (!date) return String(value || '');
    return new Intl.DateTimeFormat('en-GB', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' }).format(date);
}

function parseDate(value) {
    if (!value) return null;

    // The server may send epoch seconds or milliseconds as a number or a numeric string.
    const raw = String(value).trim();
    if (/^\d+$/.test(raw)) {
        const num = Number(raw);
        const epoch = new Date(Math.abs(num) < 1e11 ? num * 1000 : num);
        return Number.isNaN(epoch.getTime()) ? null : epoch;
    }

    const date = new Date(raw.replace(' ', 'T'));
    return Number.isNaN(date.getTime()) ? null : date;
}

export function remaining(job) {
    const date = parseDate(job.expires);
    const fallback = String(job.expires || '');
    if (!date) return { text: fallback, urgent: false, expired: false, date: fallback };

    const diff = date.getTime() - Date.now();
    if (diff <= 0) return { text: t('expired_label'), urgent: true, expired: true, date: fallback };

    const minutes = Math.floor(diff / 60000);
    const days = Math.floor(minutes / 1440);
    const hours = Math.floor((minutes % 1440) / 60);
    const mins = minutes % 60;

    let text;
    if (days > 0) text = days + t('time_day_short') + ' ' + hours + t('time_hour_short');
    else if (hours > 0) text = hours + t('time_hour_short') + ' ' + mins + t('time_minute_short');
    else text = Math.max(mins, 1) + t('time_minute_short');

    return { text, urgent: diff < 6 * 3600 * 1000, expired: false, date: fallback };
}

export function remainingHours(job) {
    const date = parseDate(job.expires);
    if (!date) return 24;
    const hours = Math.ceil((date.getTime() - Date.now()) / 3600000);
    return Math.min(Math.max(hours, 1), Number(board.cfg.maxDuration) || 72);
}

/* ---------- Derived state ---------- */

export const visibleJobs = computed(() => {
    let jobs = board.jobs[board.tab] || [];
    if (board.type !== 'all') jobs = jobs.filter((job) => job.salary_type === board.type);

    const query = board.query.trim().toLowerCase();
    if (query) {
        jobs = jobs.filter((job) =>
            [job.job_title, job.business_name, job.poster_name, job.description]
                .some((field) => field.toLowerCase().includes(query))
        );
    }
    return jobs;
});

/* ---------- Actions ---------- */

export function setTab(tab) {
    if (board.tab === tab) return;
    board.tab = tab;
}

export function openModal(component, props = {}) {
    modal.component = component;
    modal.props = props;
    modal.open = true;
}

export function closeModal() {
    modal.open = false;
    modal.component = null;
    modal.props = {};
}

function normalize(raw) {
    return {
        id: Number(raw.id),
        job_title: String(raw.job_title ?? ''),
        business_name: String(raw.business_name ?? ''),
        poster_name: String(raw.poster_name ?? ''),
        salary: Number(raw.salary) || 0,
        salary_type: String(raw.salary_type ?? ''),
        contact_number: String(raw.contact_number ?? ''),
        description: String(raw.description ?? ''),
        expires: raw.expires_at_formatted || raw.expires_at || '',
        created: raw.created_at || '',
    };
}

export async function loadTab(tab) {
    board.loading[tab] = true;

    try {
        const response = await post(tab === 'mine' ? 'getMyJobs' : 'getJobs');
        if (response && response.ok && Array.isArray(response.jobs)) {
            board.jobs[tab] = response.jobs.map(normalize);
        } else {
            toast('error', t('error_loading'));
        }
    } catch (error) {
        toast('error', t('error_timeout'));
    } finally {
        board.loading[tab] = false;
    }
}

export function refresh() {
    return Promise.all([loadTab('all'), loadTab('mine')]);
}

export async function copyContact(number) {
    try {
        const response = await post('copyContact', { number }, 5000);
        const ok = Boolean(response && response.ok);
        toast(ok ? 'success' : 'error', ok ? t('contact_copied') : t('error_saving'));
    } catch (error) {
        toast('error', t('error_timeout'));
    }
}

export function validateJob(data) {
    const limits = board.cfg.limits || {};
    const maxDuration = Number(board.cfg.maxDuration) || 72;

    if (!data.businessName || !data.jobTitle || !data.contactNumber || !data.description || data.salary === '' || !data.salaryType) {
        return t('fill_all_fields');
    }

    const salary = Number(data.salary);
    if (!Number.isFinite(salary) || salary < 0 || salary > (Number(limits.salary) || 999999999)) {
        return t('invalid_salary');
    }

    const duration = Number(data.duration);
    if (!Number.isInteger(duration) || duration < 1 || duration > maxDuration) {
        return t('invalid_duration');
    }

    if (!/^[0-9+()\-.\s]{3,}$/.test(data.contactNumber)) {
        return t('invalid_phone');
    }

    return null;
}

/* ---------- Shell ---------- */

export function openBoard(payload) {
    board.L = payload.locale || {};
    board.cfg = Object.assign({ maxDuration: 72, defaultDuration: 24, limits: {} }, payload.config || {});
    board.types = Array.isArray(payload.salaryTypes) ? payload.salaryTypes : [];
    board.tab = 'all';
    board.query = '';
    board.type = 'all';
    board.jobs = { all: [], mine: [] };
    board.loading = { all: false, mine: false };

    document.title = t('menu_title');
    board.open = true;
    refresh();
}

/** Unmounts the whole panel (v-if), so CEF releases the DOM and timers when the UI closes. */
export function hideBoard() {
    closeModal();
    clearToasts();
    board.open = false;
}

export function closeBoard() {
    if (!board.open) return;
    hideBoard();
    post('close').catch(() => {});
}
