<script setup>
import UiIcon from './UiIcon.vue';

defineProps({
    icon: { type: String, default: 'file' },
    title: { type: String, required: true },
    text: { type: String, default: '' },
});
</script>

<template>
    <div class="ui-empty">
        <UiIcon :name="icon" />
        <strong>{{ title }}</strong>
        <em v-if="text">{{ text }}</em>
    </div>
</template>
