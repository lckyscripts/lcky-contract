<script setup>
import UiIcon from './UiIcon.vue';

defineProps({
    label: { type: String, default: '' },
    icon: { type: String, default: '' },
    variant: { type: String, default: 'ghost' },
    size: { type: String, default: '' },
    block: { type: Boolean, default: false },
    type: { type: String, default: 'button' },
    disabled: { type: Boolean, default: false },
});

defineEmits(['click']);
</script>

<template>
    <button
        :type="type"
        class="ui-btn"
        :class="['ui-btn--' + variant, size ? 'ui-btn--' + size : '', { 'ui-btn--block': block }]"
        :disabled="disabled"
        @click="$emit('click', $event)"
    >
        <UiIcon v-if="icon" :name="icon" />
        <span v-if="label || $slots.default"><slot>{{ label }}</slot></span>
    </button>
</template>
