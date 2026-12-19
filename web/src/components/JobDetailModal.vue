<script setup>
import { ref, computed } from 'vue';
import { board, t, remaining, formatMoney, formatDateTime, copyContact, openModal, closeModal } from '../state/board';
import UiModal from './UiModal.vue';
import UiButton from './UiButton.vue';
import JobFormModal from './JobFormModal.vue';
import ConfirmModal from './ConfirmModal.vue';

const props = defineProps({ job: { type: Object, required: true } });

// The contact number stays hidden until the player asks for it.
const revealed = ref(false);

const left = computed(() => remaining(props.job));
const created = computed(() => formatDateTime(props.job.created));
const noteClass = computed(() => (left.value.expired ? 'is-expired' : left.value.urgent ? 'is-urgent' : ''));

function reveal() {
    revealed.value = true;
    copyContact(props.job.contact_number);
}

const edit = () => openModal(JobFormModal, { job: props.job });
const remove = () => openModal(ConfirmModal, { job: props.job });
</script>

<template>
    <UiModal :title="t('job_details')" @close="closeModal">
        <header class="detail-head">
            <h3>{{ job.job_title }}</h3>
            <p class="detail-sub">{{ job.business_name }}</p>
            <div class="payline">
                <strong>{{ formatMoney(job.salary) }}</strong>
                <em>{{ job.salary_type }}</em>
            </div>
        </header>

        <dl class="facts">
            <div>
                <dt>{{ t('poster') }}</dt>
                <dd><span>{{ job.poster_name }}</span></dd>
            </div>
            <div>
                <dt>{{ t('contact') }}</dt>
                <dd v-if="revealed">
                    <span>{{ job.contact_number }}</span>
                    <UiButton :label="t('copy')" icon="copy" variant="link" size="sm" @click="copyContact(job.contact_number)" />
                </dd>
                <dd v-else>
                    <UiButton :label="t('reveal_number')" icon="phone" variant="link" size="sm" @click="reveal" />
                </dd>
            </div>
            <div>
                <dt>{{ t('col_created') }}</dt>
                <dd><span>{{ created }}</span></dd>
            </div>
            <div>
                <dt>{{ t('expires_in') }}</dt>
                <dd>
                    <span>{{ formatDateTime(job.expires) }}</span>
                    <em :class="noteClass">{{ left.text }}</em>
                </dd>
            </div>
        </dl>

        <h4 class="section-title">{{ t('description') }}</h4>
        <p class="prose">{{ job.description || '—' }}</p>

        <template #footer>
            <UiButton v-if="board.tab === 'mine'" :label="t('update_posting')" icon="edit" @click="edit" />
            <UiButton v-if="board.tab === 'mine'" :label="t('delete_posting')" icon="trash" variant="danger" @click="remove" />
            <UiButton v-else :label="t('close')" @click="closeModal" />
        </template>
    </UiModal>
</template>
