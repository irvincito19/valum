<script lang="ts">
  import { onMount } from 'svelte';
  import { api } from '../lib/api';
  import { Calendar, Plus, ChevronLeft, ChevronRight, X, Trash2, Eye } from 'lucide-svelte';
  import dayjs from 'dayjs';
  import 'dayjs/locale/es';

  dayjs.locale('es');

  let appointments = $state<any[]>([]);
  let patients = $state<any[]>([]);
  let loading = $state(true);
  let showModal = $state(false);
  let showDayModal = $state(false);
  let currentMonth = $state(dayjs());
  let selectedDate = $state(dayjs());
  let selectedDayAppointments = $state<any[]>([]);

  let appointmentForm = $state({
    patient_id: '',
    date: dayjs().format('YYYY-MM-DD'),
    time: '',
    description: '',
    status: 'pendiente'
  });

  let slots = $state<any[]>([]);
  let loadingSlots = $state(false);

  onMount(async () => {
    await Promise.all([loadAppointments(), loadPatients()]);
  });

  async function loadSlots(date: string) {
    if (!date) return;
    loadingSlots = true;
    try {
      slots = await api.availability.getSlots(date);
    } catch (e) {
      console.error(e);
      slots = [];
    } finally {
      loadingSlots = false;
    }
  }

  // Cargar slots cuando cambie la fecha
  $effect(() => {
    if (appointmentForm.date) {
      loadSlots(appointmentForm.date);
    }
  });

  async function loadAppointments() {
    loading = true;
    try {
      const start = currentMonth.startOf('month').toISOString();
      const end = currentMonth.endOf('month').toISOString();
      appointments = await api.appointments.list(start, end);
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

  const daysInMonth = $derived.by(() => {
    const days = [];
    const startOfMonth = currentMonth.startOf('month');
    const endOfMonth = currentMonth.endOf('month');
    
    for (let i = 0; i < startOfMonth.day(); i++) {
      days.push(null);
    }
    
    for (let i = 1; i <= endOfMonth.date(); i++) {
      days.push(startOfMonth.date(i));
    }
    
    return days;
  });

  function nextMonth() {
    currentMonth = currentMonth.add(1, 'month');
    loadAppointments();
  }

  function prevMonth() {
    currentMonth = currentMonth.subtract(1, 'month');
    loadAppointments();
  }

  function openModal(date: any = null) {
    const dateStr = date ? dayjs(date).format('YYYY-MM-DD') : dayjs().format('YYYY-MM-DD');
    appointmentForm = {
      patient_id: '',
      date: dateStr,
      time: '',
      description: '',
      status: 'pendiente'
    };
    loadSlots(dateStr);
    showModal = true;
  }

  function openDayView(date: any) {
    if (!date) return;
    selectedDate = date;
    const apps = getAppointmentsForDay(date);
    selectedDayAppointments = apps;
    if (apps.length > 0) {
      showDayModal = true;
    } else {
      openModal(date);
    }
  }

  async function handleSubmit() {
    if (!appointmentForm.time) {
      alert('Por favor, selecciona un horario disponible.');
      return;
    }

    try {
      const dateTime = `${appointmentForm.date}T${appointmentForm.time}:00`;
      await api.appointments.create({
        patient_id: parseInt(appointmentForm.patient_id) || 0,
        date_time: dateTime,
        description: appointmentForm.description,
        status: appointmentForm.status
      });
      showModal = false;
      await loadAppointments();
    } catch (e) {
      alert('Error: ' + e);
    }
  }

  async function deleteAppointment(id: number) {
    if (confirm('¿Eliminar cita?')) {
      await api.appointments.delete(id);
      await loadAppointments();
    }
  }

  async function updateStatus(appt: any, newStatus: string) {
    try {
      await api.appointments.update(appt.id, {
        patient_id: appt.patient_id,
        date_time: appt.date_time,
        description: appt.description,
        status: newStatus
      });
      
      // Actualizar localmente la lista de citas del día si el modal está abierto
      selectedDayAppointments = selectedDayAppointments.map(a => 
        a.id === appt.id ? { ...a, status: newStatus } : a
      );
      
      await loadAppointments();
    } catch (e) {
      alert('Error al actualizar estado: ' + e);
    }
  }

  function getAppointmentsForDay(date: any) {
    if (!date) return [];
    const dateStr = date.format('YYYY-MM-DD');
    return appointments.filter(a => dayjs(a.date_time).format('YYYY-MM-DD') === dateStr);
  }

  const statusColors: any = {
    'pendiente': 'bg-orange-100 text-orange-700 border-orange-300',
    'atendido': 'bg-green-100 text-green-700 border-green-300',
    'cancelado': 'bg-red-100 text-red-700 border-red-300'
  };
</script>

<div class="min-h-screen px-4 py-8 bg-slate-50">
  <div class="flex flex-col md:flex-row md:items-center justify-between gap-4">
    <div>
      <h1 class="text-4xl font-black text-slate-800 uppercase tracking-tighter">Cronograma de Citas</h1>
      <p class="text-slate-500 font-medium italic">Organiza la agenda clínica de Clínica VALUM con precisión.</p>
    </div>

    <button onclick={() => openModal()} class="btn-primary flex items-center space-x-2">
      <Plus size={20} />
      <span>Nueva Cita</span>
    </button>
  </div>

  <!-- Calendar Interface -->
  <div class="card p-0 overflow-hidden border-slate-200">
    <div class="p-6 border-b border-slate-200 flex items-center justify-between bg-slate-50">
      <h2 class="text-2xl font-black text-slate-800 capitalize tracking-tighter">
        {currentMonth.format('MMMM YYYY')}
      </h2>
      <div class="flex items-center space-x-3">
        <button onclick={prevMonth} class="p-2.5 hover:bg-slate-100 rounded-2xl text-slate-500 hover:text-slate-900 transition-all">
          <ChevronLeft size={24} />
        </button>
        <button onclick={() => currentMonth = dayjs()} class="px-6 py-2 text-sm font-black bg-dent-kelly text-white rounded-xl hover:bg-dent-blue-dark transition-all uppercase tracking-widest">
          Hoy
        </button>
        <button onclick={nextMonth} class="p-2.5 hover:bg-slate-100 rounded-2xl text-slate-500 hover:text-slate-900 transition-all">
          <ChevronRight size={24} />
        </button>
      </div>
    </div>

    <div class="grid grid-cols-7 text-center border-b border-slate-100 bg-slate-50">
      {#each ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'] as day}
        <div class="py-3 text-[10px] font-black text-slate-500 uppercase tracking-[0.2em]">
          {day}
        </div>
      {/each}
    </div>

    <div class="grid grid-cols-7 grid-rows-5 auto-rows-fr min-h-[600px] bg-slate-100 gap-px">
      {#each daysInMonth as date}
        <div class="bg-white p-2 flex flex-col group min-h-[120px] border-b border-r border-slate-100 relative hover:bg-slate-50 transition-colors">
          {#if date}
            <div class="flex justify-between items-center mb-2">
              <span class="text-sm font-black {date.isSame(dayjs(), 'day') ? 'bg-dent-kelly text-white w-8 h-8 flex items-center justify-center rounded-xl shadow-lg shadow-dent-kelly/20' : 'text-slate-600'}">
                {date.date()}
              </span>
              {#if getAppointmentsForDay(date).length > 0}
                <span class="bg-dent-kelly text-white text-[10px] font-black px-2 py-0.5 rounded-lg shadow-sm">
                  {getAppointmentsForDay(date).length}
                </span>
              {/if}
            </div>

            <div class="flex-1 space-y-1 overflow-hidden mb-8">
              {#each getAppointmentsForDay(date).slice(0, 2) as appt}
                <div class="text-[9px] p-1 rounded border shadow-sm {statusColors[appt.status]} truncate font-medium">
                  {dayjs(appt.date_time).format('HH:mm')} - {appt.patient?.name || `P#${appt.patient_id}`}
                </div>
              {/each}
              {#if getAppointmentsForDay(date).length > 2}
                <div class="text-[8px] text-slate-400 font-bold pl-1 italic">
                  + {getAppointmentsForDay(date).length - 2} más
                </div>
              {/if}
            </div>

            <div class="absolute bottom-2 left-2 right-2 flex justify-between opacity-0 group-hover:opacity-100 transition-all transform translate-y-1 group-hover:translate-y-0">
              <button 
                onclick={(e) => { e.stopPropagation(); openDayView(date); }} 
                class="flex-1 mr-1 py-1.5 bg-slate-100 hover:bg-dent-kelly text-slate-700 hover:text-white rounded-xl transition-all flex items-center justify-center space-x-1 border border-slate-200 shadow-sm"
                title="Ver citas"
              >
                <Eye size={12} />
                <span class="text-[9px] font-black uppercase tracking-tighter">Ver</span>
              </button>
              <button 
                onclick={(e) => { e.stopPropagation(); openModal(date); }} 
                class="flex-1 ml-1 py-1.5 bg-slate-100 hover:bg-dent-kelly text-slate-700 hover:text-white rounded-xl transition-all flex items-center justify-center space-x-1 border border-slate-200 shadow-sm"
                title="Añadir cita"
              >
                <Plus size={12} />
                <span class="text-[9px] font-black uppercase tracking-tighter">Cita</span>
              </button>
            </div>
          {/if}
        </div>
      {/each}
    </div>
  </div>
</div>

<!-- Modal Form -->
{#if showModal}
  <div class="fixed inset-0 bg-black/60 backdrop-blur-md z-[100] flex items-center justify-center p-4">
    <div class="bg-white rounded-[2.5rem] w-full max-w-4xl shadow-2xl animate-in fade-in zoom-in duration-200 border border-slate-200 overflow-hidden">
      <div class="p-6 border-b border-slate-200 flex justify-between items-center bg-slate-50">
        <div>
          <h1 class="text-xl font-black uppercase tracking-tight text-slate-800">Programar Cita</h1>
          <p class="text-[10px] text-slate-500 font-black uppercase tracking-widest">Paso 1: Selecciona fecha y horario</p>
        </div>
        <button onclick={() => showModal = false} class="text-slate-400 hover:text-slate-700 transition-colors p-2 hover:bg-slate-100 rounded-full">
          <X size={24} />
        </button>
      </div>

      <div class="grid md:grid-cols-2 gap-0 overflow-y-auto max-h-[85vh]">
        <!-- Left: Basic Info -->
        <form onsubmit={(e) => { e.preventDefault(); handleSubmit(); }} class="p-8 space-y-6 border-r border-slate-200">
          <div>
            <label for="a-patient" class="block text-xs font-black text-slate-600 mb-3 uppercase tracking-widest">Paciente *</label>
            <select id="a-patient" bind:value={appointmentForm.patient_id} required class="input-field">
              <option value="">Selecciona un paciente</option>
              {#each patients as p}
                <option value={p.id}>{p.name}</option>
              {/each}
            </select>
          </div>
          
          <div>
            <label for="a-date" class="block text-xs font-black text-slate-600 mb-3 uppercase tracking-widest">Fecha deseada *</label>
            <input id="a-date" type="date" bind:value={appointmentForm.date} required class="input-field" />
          </div>

          <div>
            <label for="a-desc" class="block text-xs font-black text-slate-600 mb-3 uppercase tracking-widest">Descripción / Motivo</label>
            <textarea id="a-desc" bind:value={appointmentForm.description} class="input-field h-28 resize-none" placeholder="Ej. Limpieza profunda, revisión..." ></textarea>
          </div>

          <div class="flex space-x-4 pt-6">
            <button type="button" onclick={() => showModal = false} class="flex-1 px-4 py-4 border border-slate-200 rounded-2xl text-slate-600 hover:bg-slate-50 font-black uppercase text-xs tracking-widest transition-all">
              Cancelar
            </button>
            <button type="submit" disabled={!appointmentForm.time} class="flex-1 btn-primary py-4 disabled:opacity-30 disabled:cursor-not-allowed shadow-xl shadow-dent-blue/20">
              Confirmar
            </button>
          </div>
        </form>

        <!-- Right: Slot Selector -->
        <div class="p-8 bg-slate-50 flex flex-col h-full">
          <div class="block text-xs font-black text-slate-600 mb-4 uppercase tracking-widest">Horarios Disponibles</div>
          
          {#if loadingSlots}
            <div class="flex flex-col items-center justify-center flex-1 py-12 space-y-4">
              <div class="animate-spin rounded-full h-10 w-10 border-b-2 border-dent-kelly"></div>
              <span class="text-[10px] font-black text-slate-500 uppercase tracking-widest animate-pulse">Consultando agenda...</span>
            </div>
          {:else if slots.length === 0}
            <div class="flex flex-col items-center justify-center flex-1 py-12 text-center space-y-4">
              <Calendar size={48} class="text-slate-200" />
              <div class="space-y-1">
                <p class="text-sm font-bold text-slate-400 uppercase tracking-tighter">Sin Disponibilidad</p>
                <p class="text-[10px] text-slate-500 font-medium italic">No hay horarios configurados para este día.</p>
              </div>
            </div>
          {:else}
            <div class="grid grid-cols-3 gap-3 overflow-y-auto pr-2">
              {#each slots as slot}
                <button 
                  type="button"
                  onclick={() => { if (slot.available) appointmentForm.time = slot.time; }}
                  disabled={!slot.available}
                  class="py-4 px-2 rounded-2xl border text-xs font-black transition-all transform active:scale-95
                    {slot.available 
                      ? (appointmentForm.time === slot.time 
                          ? 'bg-dent-kelly border-dent-kelly text-white shadow-xl shadow-dent-kelly/30 scale-105 z-10' 
                          : 'border-slate-200 bg-white text-slate-600 hover:border-dent-kelly hover:text-dent-kelly hover:bg-dent-kelly/5')
                      : 'border-slate-100 bg-slate-50 text-slate-300 cursor-not-allowed opacity-50 grayscale'}"
                >
                  {slot.time}
                </button>
              {/each}
            </div>
            <div class="mt-8 pt-6 border-t border-slate-200">
                <div class="flex items-center justify-between text-[9px] font-black uppercase tracking-widest text-slate-500">
                    <div class="flex items-center space-x-2">
                        <div class="w-3 h-3 rounded-full bg-dent-kelly"></div>
                        <span>Seleccionado</span>
                    </div>
                    <div class="flex items-center space-x-2">
                        <div class="w-3 h-3 rounded-full bg-slate-200"></div>
                        <span>Disponible</span>
                    </div>
                    <div class="flex items-center space-x-2">
                        <div class="w-3 h-3 rounded-full bg-slate-100"></div>
                        <span>Ocupado</span>
                    </div>
                </div>
            </div>
          {/if}
        </div>
      </div>
    </div>
  </div>
{/if}

<!-- Day View Modal -->
{#if showDayModal}
  <div class="fixed inset-0 bg-black/60 backdrop-blur-md z-[110] flex items-center justify-center p-4">
    <div class="bg-white rounded-[2.5rem] w-full max-w-md shadow-2xl overflow-hidden animate-in fade-in slide-in-from-bottom-8 duration-500 border border-slate-200">
      <div class="p-6 bg-slate-50 border-b border-slate-200 flex justify-between items-center">
        <div>
          <h2 class="text-xl font-black text-slate-800 uppercase tracking-tighter">Citas del Día</h2>
          <p class="text-slate-500 text-[10px] font-black uppercase tracking-widest mt-1">{selectedDate.format('D [de] MMMM, YYYY')}</p>
        </div>
        <button onclick={() => showDayModal = false} class="p-2 hover:bg-slate-100 rounded-full transition-colors text-slate-500">
          <X size={24} />
        </button>
      </div>

      <div class="p-6 space-y-3 max-h-[400px] overflow-y-auto">
        {#each selectedDayAppointments as appt}
          <div class="flex items-start space-x-4 p-4 rounded-[1.5rem] border border-slate-200 hover:border-dent-kelly/30 hover:bg-slate-50 transition-all group">
            <div class="bg-dent-kelly text-white px-3 py-1.5 rounded-xl font-black text-xs shadow-lg shadow-dent-kelly/10">
              {dayjs(appt.date_time).format('HH:mm')}
            </div>
            <div class="flex-1">
              <h3 class="font-black text-slate-900 text-sm uppercase tracking-tight">{appt.patient?.name || `Paciente #${appt.patient_id}`}</h3>
              <p class="text-[11px] text-slate-500 italic mt-0.5">{appt.description || 'Sin descripción'}</p>
              <div class="flex flex-wrap items-center gap-2 mt-3">
                <button 
                  onclick={() => updateStatus(appt, 'atendido')}
                  disabled={appt.status === 'atendido'}
                  class="px-3 py-1.5 rounded-xl text-[9px] font-black uppercase tracking-widest transition-all
                    {appt.status === 'atendido' 
                      ? 'bg-green-100 text-green-700 border border-green-300' 
                      : 'bg-slate-50 text-slate-500 border border-slate-200 hover:border-green-400 hover:text-green-600'}"
                >
                  ✅ {appt.status === 'atendido' ? 'Atendido' : 'Atender'}
                </button>
                <button 
                  onclick={() => updateStatus(appt, 'cancelado')}
                  disabled={appt.status === 'cancelado'}
                  class="px-3 py-1.5 rounded-xl text-[9px] font-black uppercase tracking-widest transition-all
                    {appt.status === 'cancelado' 
                      ? 'bg-red-100 text-red-700 border border-red-300' 
                      : 'bg-slate-50 text-slate-500 border border-slate-200 hover:border-red-400 hover:text-red-600'}"
                >
                  ❌ {appt.status === 'cancelado' ? 'Cancelado' : 'Cancelar'}
                </button>
                {#if appt.status !== 'pendiente'}
                  <button 
                    onclick={() => updateStatus(appt, 'pendiente')}
                    class="px-3 py-1.5 rounded-xl text-[9px] font-black uppercase tracking-widest bg-slate-50 text-slate-500 border border-slate-200 hover:border-orange-400 hover:text-orange-600 transition-all"
                  >
                    ⏳ Reset
                  </button>
                {/if}
              </div>
            </div>
            <button 
              onclick={() => { deleteAppointment(appt.id); showDayModal = false; }} 
              class="text-slate-400 hover:text-red-500 transition-colors p-2 hover:bg-red-50 rounded-xl"
            >
              <Trash2 size={18} />
            </button>
          </div>
        {/each}
      </div>

      <div class="p-6 bg-slate-50 border-t border-slate-200">
        <button 
          onclick={() => { showDayModal = false; openModal(selectedDate); }}
          class="w-full btn-primary py-4 rounded-2xl flex items-center justify-center space-x-3 text-sm font-black uppercase tracking-widest"
        >
          <Plus size={20} />
          <span>Agregar otra cita</span>
        </button>
      </div>
    </div>
  </div>
{/if}

<style>
  @reference "../app.css";
  .input-field {
    @apply w-full bg-white border-slate-200 text-slate-900 p-4 rounded-2xl focus:border-dent-kelly focus:ring-1 focus:ring-dent-kelly transition-all placeholder-slate-400 text-sm;
  }
</style>
