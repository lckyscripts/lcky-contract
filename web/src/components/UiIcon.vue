<script setup>
import { computed } from 'vue';

const props = defineProps({ name: { type: String, required: true } });

// Each icon is a list of [tag, attributes] pairs drawn on a 24x24 grid.
const ICONS = {
    briefcase: [['rect', { x: 2, y: 7, width: 20, height: 14, rx: 1 }], ['path', { d: 'M16 7V5a1 1 0 0 0-1-1h-6a1 1 0 0 0-1 1v2' }]],
    search: [['circle', { cx: 11, cy: 11, r: 7 }], ['path', { d: 'm20 20-3.5-3.5' }]],
    plus: [['path', { d: 'M12 5v14M5 12h14' }]],
    user: [['circle', { cx: 12, cy: 8, r: 4 }], ['path', { d: 'M4 20c0-3.6 3.6-6 8-6s8 2.4 8 6' }]],
    clock: [['circle', { cx: 12, cy: 12, r: 10 }], ['path', { d: 'M12 7v5l3 2' }]],
    phone: [['path', { d: 'M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 1.9.7 2.8a2 2 0 0 1-.4 2.1L8.1 9.9a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.4c.9.3 1.8.6 2.8.7a2 2 0 0 1 1.7 2z' }]],
    copy: [['rect', { x: 9, y: 9, width: 11, height: 11, rx: 1 }], ['path', { d: 'M5 15H4a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h9a1 1 0 0 1 1 1v1' }]],
    edit: [['path', { d: 'M12 20h9' }], ['path', { d: 'M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z' }]],
    trash: [['path', { d: 'M3 6h18M8 6V4h8v2M19 6l-1 14H6L5 6' }]],
    x: [['path', { d: 'M18 6 6 18M6 6l12 12' }]],
    check: [['path', { d: 'M20 6 9 17l-5-5' }]],
    alert: [['path', { d: 'M12 8v5M12 16h.01' }], ['rect', { x: 3, y: 3, width: 18, height: 18, rx: 1 }]],
    info: [['path', { d: 'M12 16v-5M12 8h.01' }], ['rect', { x: 3, y: 3, width: 18, height: 18, rx: 1 }]],
    file: [['path', { d: 'M14 2H6v20h12V8z' }], ['path', { d: 'M14 2v6h6M8 13h8M8 17h6' }]],
};

const shapes = computed(() => ICONS[props.name] || []);
</script>

<template>
    <svg class="icon" viewBox="0 0 24 24" aria-hidden="true">
        <component v-for="(shape, index) in shapes" :is="shape[0]" v-bind="shape[1]" :key="index" />
    </svg>
</template>
