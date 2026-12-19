import { reactive } from 'vue';

export const toasts = reactive([]);

let nextId = 0;

export function toast(tone, text) {
    const id = ++nextId;
    toasts.push({ id, tone, text });
    setTimeout(() => dismiss(id), 3600);
}

export function dismiss(id) {
    const index = toasts.findIndex((item) => item.id === id);
    if (index !== -1) toasts.splice(index, 1);
}

export function clearToasts() {
    toasts.splice(0, toasts.length);
}
