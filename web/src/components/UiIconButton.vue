<script setup>
import UiIcon from './UiIcon.vue';

defineProps({
    icon: { type: String, required: true },
    label: { type: String, default: '' },
});

defineEmits(['click']);
</script>

<template>
    <button type="button" class="ui-icon-btn" :aria-label="label" @click="$emit('click', $event)">
        <UiIcon :name="icon" />
    </button>
</template>
