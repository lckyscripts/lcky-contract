<script setup>
import { computed } from 'vue';
import { t, remaining, formatMoney, formatDateTime } from '../state/board';

const props = defineProps({ job: { type: Object, required: true } });

defineEmits(['open']);

const left = computed(() => remaining(props.job));
const created = computed(() => formatDateTime(props.job.created));
const expClass = computed(() => (left.value.expired ? 'is-expired' : left.value.urgent ? 'is-urgent' : ''));
</script>

<template>
    <button type="button" class="card" @click="$emit('open', job)">
        <div class="card-top">
            <div class="card-main">
                <strong class="card-title">{{ job.job_title }}</strong>
                <span class="card-sub">
                    <em>{{ job.business_name }}</em><span class="sep">—</span>{{ job.poster_name }}
                </span>
            </div>
            <div class="card-pay">
                <strong>{{ formatMoney(job.salary) }}</strong>
                <em>{{ job.salary_type }}</em>
            </div>
        </div>

        <p class="card-desc">{{ job.description }}</p>

        <dl class="card-meta">
            <div>
                <dt>{{ t('col_created') }}</dt>
                <dd>{{ created }}</dd>
            </div>
            <div>
                <dt>{{ t('col_time_left') }}</dt>
                <dd :class="expClass">{{ left.text }}</dd>
            </div>
        </dl>
    </button>
</template>
