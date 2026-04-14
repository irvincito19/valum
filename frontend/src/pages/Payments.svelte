<script lang="ts">
  import { onMount } from 'svelte';
  import { api } from '../lib/api';
  import { CreditCard, Plus, Search, User, DollarSign, Calendar, X } from 'lucide-svelte';
  import dayjs from 'dayjs';

  let payments: any[] = [];
  let patients: any[] = [];
  let loading = true;
  let showModal = false;

  // Form state
  let paymentForm = {
    patient_id: '',
    amount: '',
    method: 'efectivo',
    description: ''
  };

  onMount(async () => {
    await Promise.all([loadPayments(), loadPatients()]);
  });

  async function loadPayments() {
    loading = true;
    try {
      payments = await api.payments.list();
      payments.sort((a, b) => dayjs(b.date).unix() - dayjs(a.date).unix());
    } catch (e) {
      console.error(e);
    } finally {
      loading = false;
    }
  }

  async function loadPatients() {
    try {
      patients = await api.patients.list();
    } catch (e) {
      console.error(e);
    }
  }
  function openModal() {
    paymentForm = { patient_id: '', amount: '', method: 'efectivo', description: '' };
    showModal = true;
  }

  async function handleSubmit() {
    try {
      await api.payments.create({
        ...paymentForm,
        patient_id: parseInt(paymentForm.patient_id),
        amount: parseFloat(paymentForm.amount)
      });
      showModal = false;
      await loadPayments();
      paymentForm = { patient_id: '', amount: '', method: 'efectivo', description: '' };
    } catch (e) {
      alert('Error: ' + e);
    }
  }

  function getPatientName(id: number) {
    const p = patients.find(p => p.id === id);
    return p ? p.name : `ID: ${id}`;
  }

  const methodColors: any = {
    'efectivo': 'bg-green-100 text-green-700 border border-green-300',
    'tarjeta': 'bg-blue-100 text-blue-700 border border-blue-300',
    'transferencia': 'bg-purple-100 text-purple-700 border border-purple-300'
  };

</script>

<div class="min-h-screen px-4 py-8 bg-slate-50">
  <div class="flex flex-col md:flex-row md:items-center justify-between gap-4">
    <div>
      <h1 class="text-3xl font-black text-slate-800 uppercase tracking-tight">Control de Pagos</h1>
      <p class="text-slate-500 font-medium italic">Historial financiero y registro de ingresos de Clínica VALUM.</p>
    </div>
    <button on:click={openModal} class="btn-primary flex items-center space-x-2">
      <Plus size={20} />
      <span>Registrar Pago</span>
    </button>
  </div>

  <!-- Summary Cards -->
  <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
    <div class="card border-slate-200 shadow-sm">
      <p class="text-[10px] text-slate-500 font-black uppercase tracking-[0.2em] mb-2">Total Cobrado (Mes)</p>
      <p class="text-3xl font-black text-slate-900 tracking-tighter">$ {payments.reduce((acc, p) => acc + p.amount, 0).toLocaleString()}</p>
    </div>
  </div>

  <!-- Payments Table -->
  <div class="card p-0 overflow-hidden border-slate-200 shadow-sm">
    <div class="overflow-x-auto">
      <table class="w-full text-left">
        <thead class="bg-slate-50 border-b border-slate-200">
          <tr>
            <th class="px-6 py-4 text-[10px] font-black text-slate-500 uppercase tracking-widest">Fecha</th>
            <th class="px-6 py-4 text-[10px] font-black text-slate-500 uppercase tracking-widest">Paciente</th>
            <th class="px-6 py-4 text-[10px] font-black text-slate-500 uppercase tracking-widest">Monto</th>
            <th class="px-6 py-4 text-[10px] font-black text-slate-500 uppercase tracking-widest">Método</th>
            <th class="px-6 py-4 text-[10px] font-black text-slate-500 uppercase tracking-widest">Descripción</th>
          </tr>
        </thead>

        <tbody class="divide-y divide-slate-100">
          {#if loading}
            {#each Array(5) as _}
              <tr class="animate-pulse">
                <td colspan="5" class="px-6 py-4 h-12 bg-slate-50"></td>
              </tr>
            {/each}
          {:else if payments.length === 0}
            <tr>
              <td colspan="5" class="px-6 py-12 text-center text-slate-400">No hay pagos registrados aún.</td>
            </tr>
          {:else}
            {#each payments as payment}
              <tr class="hover:bg-slate-50 transition-colors border-b border-slate-100 last:border-0 group">
                <td class="px-6 py-4 text-sm text-slate-500 font-medium">
                  {dayjs(payment.date).format('DD/MM/YYYY')}
                </td>
                <td class="px-6 py-4 font-black text-slate-900 text-lg tracking-tight uppercase">
                  {getPatientName(payment.patient_id)}
                </td>
                <td class="px-6 py-4 font-black text-dent-kelly text-xl tracking-tighter">
                  $ {payment.amount.toLocaleString()}
                </td>
                <td class="px-6 py-4">
                  <span class="px-3 py-1 rounded-xl text-[10px] font-black uppercase shadow-sm {methodColors[payment.method]}">
                    {payment.method}
                  </span>
                </td>
                <td class="px-6 py-4 text-sm text-slate-500 italic font-medium">
                  {payment.description || '--'}
                </td>
              </tr>
            {/each}
          {/if}
        </tbody>
      </table>
    </div>
  </div>
</div>

<!-- Modal Form -->
{#if showModal}
  <div class="fixed inset-0 bg-black/50 backdrop-blur-md z-[100] flex items-center justify-center p-4">
    <div class="bg-white rounded-[2.5rem] w-full max-w-lg shadow-2xl animate-in fade-in zoom-in duration-300 border border-slate-200">
      <div class="p-6 border-b border-slate-200 flex justify-between items-center">
        <h2 class="text-2xl font-black text-slate-800 uppercase tracking-tight">Registrar Nuevo Pago</h2>
        <button on:click={() => showModal = false} class="text-slate-400 hover:text-slate-700 transition-colors">
          <X size={28} />
        </button>
      </div>

      <form on:submit|preventDefault={handleSubmit} class="p-6 space-y-4">
        <div>
          <label for="pay-patient" class="block text-sm font-medium text-slate-600 mb-1">Paciente *</label>
          <select id="pay-patient" bind:value={paymentForm.patient_id} required class="input-field">
            <option value="">Selecciona un paciente</option>
            {#each patients as p}
              <option value={p.id}>{p.name}</option>
            {/each}
          </select>
        </div>

        <div>
          <label for="pay-amount" class="block text-sm font-medium text-slate-600 mb-1">Monto ($) *</label>
          <div class="relative">
            <DollarSign class="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" size={18} />
            <input id="pay-amount" type="number" step="0.01" bind:value={paymentForm.amount} required class="input-field pl-10" placeholder="0.00" />
          </div>
        </div>

        <div>
          <label for="pay-method" class="block text-sm font-medium text-slate-600 mb-1">Método de Pago</label>
          <select id="pay-method" bind:value={paymentForm.method} class="input-field">
            <option value="efectivo">Efectivo</option>
            <option value="tarjeta">Tarjeta</option>
            <option value="transferencia">Transferencia</option>
          </select>
        </div>

        <div>
          <label for="pay-desc" class="block text-sm font-medium text-slate-600 mb-1">Concepto / Descripción</label>
          <input id="pay-desc" type="text" bind:value={paymentForm.description} class="input-field" placeholder="Menciona el tratamiento..." />
        </div>

        <div class="flex space-x-4 pt-4">
          <button type="button" on:click={() => showModal = false} class="flex-1 px-4 py-2 border border-slate-200 rounded-xl text-slate-600 hover:bg-slate-50 font-bold transition-all">
            Cancelar
          </button>
          <button type="submit" class="flex-1 btn-primary">
            Registrar Ingreso
          </button>
        </div>
      </form>
    </div>
  </div>
{/if}
