<script setup>
defineProps({
    label: { type: String, required: true },
    hint: { type: String, default: '' },
    note: { type: String, default: '' },
});
</script>

<template>
    <div class="ui-field">
        <label class="ui-field__label">{{ label }}</label>
        <slot />
        <div v-if="hint || note || $slots.hint || $slots.note" class="ui-field__hint">
            <span><slot name="hint">{{ hint }}</slot></span>
            <span><slot name="note">{{ note }}</slot></span>
        </div>
    </div>
</template>
