<script setup>
import { computed, onMounted, onBeforeUnmount } from 'vue';
import {
    board, modal, t, visibleJobs,
    openBoard, hideBoard, closeBoard, setTab, openModal, closeModal,
} from './state/board';
import { onNuiMessage } from './composables/useNui';
import UiIcon from './components/UiIcon.vue';
import UiButton from './components/UiButton.vue';
import UiEmpty from './components/UiEmpty.vue';
import UiSkeleton from './components/UiSkeleton.vue';
import UiToasts from './components/UiToasts.vue';
import RailEntry from './components/RailEntry.vue';
import JobCard from './components/JobCard.vue';
import JobDetailModal from './components/JobDetailModal.vue';
import JobFormModal from './components/JobFormModal.vue';

const SKELETONS = [1, 2, 3, 4];

const isFiltered = computed(() =>
    (board.jobs[board.tab] || []).length > 0 || board.query.trim() !== '' || board.type !== 'all'
);

const emptyState = computed(() => (isFiltered.value
    ? { icon: 'search', title: t('no_results'), text: t('no_results_hint') }
    : { icon: 'briefcase', title: t(board.tab === 'mine' ? 'no_own_jobs' : 'no_active_jobs'), text: '' }
));

function createPosting() {
    openModal(JobFormModal, { job: null });
}

function showDetails(job) {
    openModal(JobDetailModal, { job });
}

function onKeydown(event) {
    if (event.key !== 'Escape') return;
    if (modal.open) closeModal();
    else closeBoard();
}

function onBackdrop() {
    if (!modal.open) closeBoard();
}

function onContextMenu(event) {
    event.preventDefault();
}

let offMessage;

onMounted(() => {
    offMessage = onNuiMessage((data) => {
        if (data.action === 'open') openBoard(data);
        else if (data.action === 'close') hideBoard();
    });
    document.addEventListener('keydown', onKeydown);
    document.addEventListener('contextmenu', onContextMenu);
});

onBeforeUnmount(() => {
    offMessage();
    document.removeEventListener('keydown', onKeydown);
    document.removeEventListener('contextmenu', onContextMenu);
});
</script>

<template>
    <div v-if="board.open" class="app" @mousedown.self="onBackdrop">
        <div class="panel">
            <div class="panel-esc">
                <kbd>ESC</kbd>
                <span>{{ t('close') }}</span>
            </div>

            <aside class="rail">
                <header class="brand">
                    <span class="brand-mark">JC</span>
                    <div class="brand-text">
                        <strong>{{ t('menu_title') }}</strong>
                        <em>{{ t('job_center') }}</em>
                    </div>
                </header>

                <nav class="entries">
                    <RailEntry tab="all" main :count="board.jobs.all.length" />
                    <RailEntry tab="mine" :count="board.jobs.mine.length" />
                </nav>

                <div class="rail-foot">
                    <UiButton variant="primary" block icon="plus" :label="t('create_job_short')" @click="createPosting" />
                </div>
            </aside>

            <main class="listing">
                <header class="listing-head">
                    <div class="listing-title">
                        <h2>{{ t(board.tab === 'mine' ? 'my_jobs' : 'view_jobs') }}</h2>
                        <span class="listing-count">{{ board.loading[board.tab] ? '' : t('postings_count', visibleJobs.length) }}</span>
                    </div>
                    <div class="listing-tools">
                        <label class="search">
                            <UiIcon name="search" />
                            <input v-model="board.query" type="text" autocomplete="off" spellcheck="false" :placeholder="t('search_placeholder')" />
                        </label>
                        <div class="filters">
                            <button type="button" class="filter" :class="{ 'is-active': board.type === 'all' }" @click="board.type = 'all'">
                                {{ t('filter_all') }}
                            </button>
                            <button
                                v-for="type in board.types"
                                :key="type.value"
                                type="button"
                                class="filter"
                                :class="{ 'is-active': board.type === type.value }"
                                @click="board.type = type.value"
                            >
                                {{ type.label }}
                            </button>
                        </div>
                    </div>
                </header>

                <section class="grid">
                    <template v-if="board.loading[board.tab]">
                        <UiSkeleton v-for="n in SKELETONS" :key="n" />
                    </template>
                    <UiEmpty v-else-if="!visibleJobs.length" v-bind="emptyState" />
                    <template v-else>
                        <JobCard v-for="job in visibleJobs" :key="job.id" :job="job" @open="showDetails" />
                    </template>
                </section>
            </main>

            <UiToasts />
        </div>

        <div class="modal-root" :class="{ 'is-open': modal.open }" @mousedown.self="closeModal">
            <component :is="modal.component" v-if="modal.open" v-bind="modal.props" />
        </div>
    </div>
</template>
