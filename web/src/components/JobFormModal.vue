<script setup>
import { ref, computed } from 'vue';
import { board, t, validateJob, refresh, closeModal, remainingHours } from '../state/board';
import { post } from '../composables/useNui';
import { toast } from '../composables/useToast';
import UiModal from './UiModal.vue';
import UiField from './UiField.vue';
import UiButton from './UiButton.vue';
import UiSelect from './UiSelect.vue';

const props = defineProps({ job: { type: Object, default: null } });

const isEdit = computed(() => Boolean(props.job));
const limits = board.cfg.limits || {};
const maxDuration = Number(board.cfg.maxDuration) || 72;
const descMax = Number(limits.description) || 2000;

const form = ref({
    businessName: props.job ? props.job.business_name : '',
    jobTitle: props.job ? props.job.job_title : '',
    salary: props.job ? String(props.job.salary) : '',
    salaryType: props.job ? props.job.salary_type : (board.types[0] ? board.types[0].value : ''),
    contactNumber: props.job ? props.job.contact_number : '',
    duration: String(props.job ? remainingHours(props.job) : (Number(board.cfg.defaultDuration) || 24)),
    description: props.job ? props.job.description : '',
});

const error = ref('');
const busy = ref(false);

async function submit() {
    const data = {
        businessName: form.value.businessName.trim(),
        jobTitle: form.value.jobTitle.trim(),
        salary: form.value.salary,
        salaryType: form.value.salaryType,
        contactNumber: form.value.contactNumber.trim(),
        duration: form.value.duration,
        description: form.value.description.trim(),
    };

    const message = validateJob(data);
    if (message) {
        error.value = message;
        return;
    }

    error.value = '';
    busy.value = true;
    try {
        const response = await post(isEdit.value ? 'updateJob' : 'createJob', isEdit.value ? Object.assign({ id: props.job.id }, data) : data);
        if (!response || response.ok !== true) {
            error.value = (response && response.error) || t('error_saving');
            return;
        }

        closeModal();
        toast('success', t(isEdit.value ? 'job_updated' : 'job_created'));

        board.tab = 'mine';
        await refresh();
    } catch (err) {
        error.value = t('error_timeout');
    } finally {
        busy.value = false;
    }
}
</script>

<template>
    <UiModal :title="t(isEdit ? 'update_posting' : 'create_job')" as-form @close="closeModal" @submit="submit">
        <div class="ui-form-row">
            <UiField :label="t('business_name')">
                <input v-model="form.businessName" class="ui-input" type="text" autocomplete="off" spellcheck="false" :maxlength="limits.businessName || 100" />
            </UiField>
            <UiField :label="t('job_title')">
                <input v-model="form.jobTitle" class="ui-input" type="text" autocomplete="off" spellcheck="false" :maxlength="limits.jobTitle || 100" />
            </UiField>
        </div>

        <div class="ui-form-row">
            <UiField :label="t('salary')">
                <input v-model="form.salary" class="ui-input" type="number" min="0" step="1" :max="limits.salary || 999999999" />
            </UiField>
            <UiField :label="t('salary_type')">
                <UiSelect v-model="form.salaryType" :options="board.types" />
            </UiField>
        </div>

        <div class="ui-form-row">
            <UiField :label="t('contact_number')">
                <input v-model="form.contactNumber" class="ui-input" type="text" autocomplete="off" spellcheck="false" :maxlength="limits.contactNumber || 50" />
            </UiField>
            <UiField :label="t('duration')" :hint="t('duration_hint')">
                <input v-model="form.duration" class="ui-input" type="number" min="1" step="1" :max="maxDuration" />
            </UiField>
        </div>

        <UiField :label="t('description')" :note="form.description.length + ' / ' + descMax">
            <textarea v-model="form.description" class="ui-textarea" rows="5" spellcheck="false" :maxlength="descMax"></textarea>
        </UiField>

        <div class="ui-error" :class="{ 'is-visible': !!error }" role="alert">{{ error }}</div>

        <template #footer>
            <UiButton :label="t('cancel')" @click="closeModal" />
            <UiButton :label="t('save')" variant="primary" type="submit" :disabled="busy" />
        </template>
    </UiModal>
</template>
