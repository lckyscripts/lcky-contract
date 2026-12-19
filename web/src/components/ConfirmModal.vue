<script setup>
import { ref } from 'vue';
import { board, t, refresh, closeModal } from '../state/board';
import { post } from '../composables/useNui';
import { toast } from '../composables/useToast';
import UiModal from './UiModal.vue';
import UiButton from './UiButton.vue';

const props = defineProps({ job: { type: Object, required: true } });

const busy = ref(false);

async function confirm() {
    busy.value = true;
    try {
        const response = await post('deleteJob', { id: props.job.id });
        if (!response || response.ok !== true) {
            toast('error', t('error_saving'));
            return;
        }

        closeModal();
        toast('success', t('job_deleted'));
        await refresh();
    } catch (err) {
        toast('error', t('error_timeout'));
    } finally {
        busy.value = false;
    }
}
</script>

<template>
    <UiModal :title="t('delete_posting')" size="sm" @close="closeModal">
        <p class="ui-modal__lead">{{ t('confirm_delete') }}</p>
        <p class="ui-modal__note">{{ job.job_title }} — {{ job.business_name }}</p>

        <template #footer>
            <UiButton :label="t('cancel')" @click="closeModal" />
            <UiButton :label="t('confirm')" variant="danger" :disabled="busy" @click="confirm" />
        </template>
    </UiModal>
</template>
