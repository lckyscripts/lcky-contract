<script setup>
import { ref, onMounted } from 'vue';
import UiIconButton from './UiIconButton.vue';

defineProps({
    title: { type: String, required: true },
    size: { type: String, default: '' },
    asForm: { type: Boolean, default: false },
});

const emit = defineEmits(['close', 'submit']);
const root = ref(null);

onMounted(() => {
    const first = root.value && root.value.querySelector('input, select, textarea');
    if (first) first.focus();
});
</script>

<template>
    <component
        :is="asForm ? 'form' : 'div'"
        ref="root"
        class="ui-modal"
        :class="size ? 'ui-modal--' + size : ''"
        role="dialog"
        aria-modal="true"
        :novalidate="asForm || null"
        @submit.prevent="emit('submit')"
    >
        <header class="ui-modal__head">
            <h2>{{ title }}</h2>
            <UiIconButton icon="x" :label="title" @click="emit('close')" />
        </header>
        <div class="ui-modal__body">
            <slot />
        </div>
        <div class="ui-modal__footer">
            <slot name="footer" />
        </div>
    </component>
</template>
