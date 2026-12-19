const RESOURCE = (typeof GetParentResourceName === 'function' && GetParentResourceName()) || 'lcky-contract';

/** Calls a RegisterNUICallback on the Lua side and resolves with its JSON answer. */
export async function post(name, data, timeout = 12000) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeout);

    try {
        const response = await fetch('https://' + RESOURCE + '/' + name, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(data || {}),
            signal: controller.signal,
        });
        return await response.json();
    } finally {
        clearTimeout(timer);
    }
}

/** Subscribes to SendNUIMessage payloads; returns an unsubscribe function. */
export function onNuiMessage(handler) {
    const listener = (event) => handler(event.data || {});
    window.addEventListener('message', listener);
    return () => window.removeEventListener('message', listener);
}
