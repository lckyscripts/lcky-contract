<script setup>
import { board, setTab, t } from '../state/board';

defineProps({
    tab: { type: String, required: true },
    count: { type: Number, default: 0 },
    main: { type: Boolean, default: false },
});
</script>

<template>
    <button type="button" class="entry" :class="{ 'entry--main': main, 'is-active': board.tab === tab }" @click="setTab(tab)">
        <span class="entry-count">{{ count }}</span>
        <span class="entry-text">
            <strong>{{ t(main ? 'view_jobs' : 'my_jobs') }}</strong>
            <em>{{ t(main ? 'view_jobs_desc' : 'my_jobs_desc') }}</em>
        </span>
    </button>
</template>
