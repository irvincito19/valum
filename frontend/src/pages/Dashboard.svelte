<script lang="ts">
  import { onMount } from 'svelte';
  import { link } from 'svelte-spa-router';
  import { api } from '../lib/api';
  import { auth } from '../lib/stores/auth';
  import { Users, Calendar, CreditCard, Clock, ChevronRight } from 'lucide-svelte';
  import dayjs from 'dayjs';
  import 'dayjs/locale/es';

  dayjs.locale('es');

  let stats = {
    patients: 0,
    appointmentsToday: 0,
    pendingPayments: 0
  };
  let recentAppointments: any[] = [];
  let loading = true;

  onMount(async () => {
    try {
      const patients = await api.patients.list();
      const today = dayjs().format('YYYY-MM-DD');
      const startOfDay = dayjs().startOf('day').toISOString();
      const endOfDay = dayjs().endOf('day').toISOString();
      
      const appointments = await api.appointments.list(startOfDay, endOfDay);
      
      stats.patients = patients.length;
      stats.appointmentsToday = appointments.length;
      recentAppointments = appointments.slice(0, 5);
    } catch (e) {
      console.error(e);
    } finally {
      loading = false;
    }
  });
</script>

<div class="min-h-screen px-4 py-8 bg-slate-50">
  <div class="flex flex-col md:flex-row md:items-center justify-between gap-4">
    <div>
      <h1 class="text-4xl font-black text-slate-800 uppercase tracking-tighter">Bienvenido, {$auth.user?.full_name || $auth.user?.username}</h1>
      <p class="text-slate-500 font-medium italic">Resumen clínico de hoy, {dayjs().format('D [de] MMMM, YYYY')}</p>
    </div>
  </div>

  <!-- Stats Grid -->
  <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
    <div class="card flex items-center space-x-4 border-l-4 border-dent-kelly">
      <div class="p-4 bg-dent-kelly/10 rounded-2xl text-dent-kelly shadow-inner">
        <Users size={28} />
      </div>
      <div>
        <p class="text-xs text-slate-500 font-bold uppercase tracking-widest">Pacientes</p>
        <p class="text-3xl font-black text-slate-900 tracking-tighter uppercase">{stats.patients}</p>
      </div>
    </div>

    <div class="card flex items-center space-x-4 border-l-4 border-dent-mint">
      <div class="p-4 bg-dent-mint/10 rounded-2xl text-dent-kelly shadow-inner">
        <Calendar size={28} />
      </div>
      <div>
        <p class="text-xs text-slate-500 font-bold uppercase tracking-widest">Citas Hoy</p>
        <p class="text-3xl font-black text-slate-900 tracking-tighter uppercase">{stats.appointmentsToday}</p>
      </div>
    </div>

    <div class="card flex items-center space-x-4 border-l-4 border-emerald-400">
      <div class="p-4 bg-emerald-50 rounded-2xl text-emerald-500 shadow-inner">
        <CreditCard size={28} />
      </div>
      <div>
        <p class="text-xs text-slate-500 font-bold uppercase tracking-widest">Actividad</p>
        <p class="text-lg font-black text-slate-900 uppercase tracking-tighter">Finanzas</p>
      </div>
    </div>
  </div>

  <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
    <!-- Today's Appointments -->
    <div class="card border-slate-200">
      <div class="flex items-center justify-between mb-8">
        <h2 class="text-xl font-black text-slate-800 flex items-center space-x-2 uppercase tracking-tight">
          <Clock size={24} class="text-dent-kelly" />
          <span>Agenda Próxima</span>
        </h2>
        <a href="/appointments" use:link class="text-dent-kelly text-sm font-black hover:text-dent-blue-dark transition-colors uppercase italic tracking-widest">Ver Todo</a>
      </div>

      {#if loading}
        <div class="space-y-4">
          <div class="h-16 bg-slate-100 animate-pulse rounded-2xl"></div>
          <div class="h-16 bg-slate-100 animate-pulse rounded-2xl"></div>
        </div>
      {:else if recentAppointments.length === 0}
        <div class="text-center py-12 text-slate-500 bg-slate-50 rounded-3xl border border-dashed border-slate-200 italic">
          No hay citas programadas para hoy.
        </div>
      {:else}
        <div class="space-y-3">
          {#each recentAppointments as appt}
            <div class="flex items-center justify-between p-5 bg-slate-50 hover:bg-slate-100 rounded-3xl transition-all border border-transparent hover:border-slate-200 group">
              <div class="flex items-center space-x-4">
                <div class="bg-dent-kelly text-white text-xs font-black px-4 py-2 rounded-xl shadow-lg shadow-dent-kelly/20">
                  {dayjs(appt.date_time).format('HH:mm')}
                </div>
                <div>
                  <p class="font-black text-slate-900 text-lg tracking-tight uppercase">{appt.patient?.name || `Paciente #${appt.patient_id}`}</p>
                  <p class="text-xs text-slate-500 truncate max-w-[200px] font-medium italic">{appt.description || 'Consulta Dental'}</p>
                </div>
              </div>
              <ChevronRight size={20} class="text-slate-300 group-hover:text-dent-kelly transition-colors" />
            </div>
          {/each}
        </div>
      {/if}
    </div>

    <!-- Quick Actions -->
    <div class="card border-slate-200 relative overflow-hidden flex flex-col justify-center py-10">
      <div class="absolute -right-20 -top-20 w-64 h-64 bg-dent-kelly/5 rounded-full blur-[100px]"></div>
      <h2 class="text-2xl font-black text-slate-800 mb-8 uppercase tracking-tighter text-center">Acciones Rápidas</h2>
      <div class="grid grid-cols-1 sm:grid-cols-2 gap-6 relative z-10 px-4">
        <a href="/patients" use:link class="p-8 bg-slate-50 rounded-[2.5rem] border border-slate-200 flex flex-col items-center text-center space-y-4 hover:bg-dent-kelly/5 hover:border-dent-kelly/30 transition-all hover:scale-105 shadow-sm">
          <div class="p-4 bg-dent-kelly text-white rounded-2xl shadow-xl shadow-dent-kelly/20">
            <Users size={28} />
          </div>
          <span class="font-black text-slate-700 uppercase text-xs tracking-[0.2em]">Nuevo Paciente</span>
        </a>
        <a href="/appointments" use:link class="p-8 bg-slate-50 rounded-[2.5rem] border border-slate-200 flex flex-col items-center text-center space-y-4 hover:bg-dent-kelly/5 hover:border-dent-kelly/30 transition-all hover:scale-105 shadow-sm">
          <div class="p-4 bg-dent-kelly text-white rounded-2xl shadow-xl shadow-dent-kelly/20">
            <Calendar size={28} />
          </div>
          <span class="font-black text-slate-700 uppercase text-xs tracking-[0.2em]">Agendar Cita</span>
        </a>
      </div>

      <div class="mt-12 p-8 bg-slate-50 rounded-[2.5rem] border border-slate-200 mx-4">
        <h3 class="text-[10px] font-black text-dent-kelly uppercase tracking-[0.3em] mb-3 text-center">Inspiración Diaria</h3>
        <p class="text-sm text-slate-600 italic leading-relaxed text-center">"Tu talento y pasión cambian vidas a través de sonrisas."</p>
      </div>
    </div>
  </div>
</div>
