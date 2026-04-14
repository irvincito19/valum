<script lang="ts">
  import { auth } from '../lib/stores/auth';
  import { push } from 'svelte-spa-router';
  import { LogIn } from 'lucide-svelte';

  let username = '';
  let password = '';
  let error = '';
  let loading = false;

  async function handleLogin() {
    error = '';
    loading = true;
    try {
      const formData = new FormData();
      formData.append('username', username);
      formData.append('password', password);
      await auth.login(formData);
      push('/');
    } catch (e: any) {
      error = e.message || 'Error al iniciar sesión';
    } finally {
      loading = false;
    }
  }
</script>

<div class="min-h-screen flex items-center justify-center px-4 bg-dent-forest">
  <div class="max-w-md w-full bg-white rounded-3xl shadow-2xl p-8 border border-dent-gray-light">
    <div class="text-center mb-8">
      <div class="bg-dent-kelly/10 w-24 h-24 rounded-3xl flex items-center justify-center mx-auto mb-6 p-3 shadow-inner border border-dent-kelly/20">
        <img src="/logo.png" alt="VALUM Logo" class="w-full h-full object-contain rounded-2xl bg-white p-1.5 shadow-sm" />
      </div>
      <h1 class="text-3xl font-black text-gray-900 uppercase tracking-tighter">VALUM</h1>
      <p class="text-dent-gray-dark mt-2 font-medium italic">Odontología Integral</p>
    </div>


    <form on:submit|preventDefault={handleLogin} class="space-y-6">
      <div>
        <label for="username" class="block text-sm font-medium text-dent-gray-dark mb-1">Usuario</label>
        <input
          id="username"
          type="text"
          bind:value={username}
          required
          class="input-field"
          placeholder="nombre_usuario"
        />
      </div>

      <div>
        <label for="password" class="block text-sm font-medium text-dent-gray-dark mb-1">Contraseña</label>
        <input
          id="password"
          type="password"
          bind:value={password}
          required
          class="input-field"
          placeholder="••••••••"
        />
      </div>

      {#if error}
        <div class="bg-red-50 text-red-600 p-3 rounded-xl text-sm border border-red-200">
          {error}
        </div>
      {/if}

      <button
        type="submit"
        disabled={loading}
        class="w-full btn-primary py-3 flex items-center justify-center space-x-2"
      >
        {#if loading}
          <div class="animate-spin rounded-full h-5 w-5 border-b-2 border-white"></div>
        {:else}
          <span>Entrar al Sistema</span>
        {/if}
      </button>
    </form>
    
    <div class="mt-6 pt-6 border-t border-dent-gray-light text-center text-xs text-dent-gray-dark italic">
      &copy; 2026 VALUM - Gestión Dental Profesional
    </div>
  </div>
</div>
