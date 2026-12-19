<script setup>
import UiIcon from './UiIcon.vue';
import { toasts } from '../composables/useToast';

const iconFor = (tone) => (tone === 'success' ? 'check' : tone === 'error' ? 'alert' : 'info');
</script>

<template>
    <div class="toasts">
        <TransitionGroup name="toast">
            <div v-for="item in toasts" :key="item.id" class="ui-toast" :class="'ui-toast--' + item.tone">
                <UiIcon :name="iconFor(item.tone)" />
                <span>{{ item.text }}</span>
            </div>
        </TransitionGroup>
    </div>
</template>
