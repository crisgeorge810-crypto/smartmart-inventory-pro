/* SmartMart Supabase email OTP helper.
 * This module is a safe foundation and is not yet wired into the local sign-in flow.
 * It deliberately does not grant access to local business data by itself.
 */
(() => {
  'use strict';

  const config = window.SMARTMART_SUPABASE_CONFIG;
  let client = null;

  function getClient() {
    if (client) return client;
    if (!config || !config.url || !config.publishableKey) {
      throw new Error('SmartMart cloud sign-in is not configured.');
    }
    if (!window.supabase || typeof window.supabase.createClient !== 'function') {
      throw new Error('The Supabase sign-in library is unavailable. Check your internet connection and reload.');
    }
    client = window.supabase.createClient(config.url, config.publishableKey, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true
      }
    });
    return client;
  }

  async function sendEmailOtp(email) {
    const normalized = String(email || '').trim().toLowerCase();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(normalized)) {
      throw new Error('Enter a valid email address.');
    }
    const { error } = await getClient().auth.signInWithOtp({
      email: normalized,
      options: { shouldCreateUser: true }
    });
    if (error) throw error;
    return { email: normalized };
  }

  async function verifyEmailOtp(email, token) {
    const normalized = String(email || '').trim().toLowerCase();
    const code = String(token || '').trim();
    if (!/^\d{6}$/.test(code)) throw new Error('Enter the 6-digit code from your email.');
    const { data, error } = await getClient().auth.verifyOtp({
      email: normalized,
      token: code,
      type: 'email'
    });
    if (error) throw error;
    if (!data.session || !data.user) throw new Error('Email verification did not create a valid session.');
    return { user: data.user, session: data.session };
  }

  async function getSession() {
    const { data, error } = await getClient().auth.getSession();
    if (error) throw error;
    return data.session || null;
  }

  async function getVerifiedUser() {
    const { data, error } = await getClient().auth.getUser();
    if (error) throw error;
    return data.user || null;
  }

  async function signOut() {
    const { error } = await getClient().auth.signOut();
    if (error) throw error;
  }

  function onAuthStateChange(callback) {
    const { data } = getClient().auth.onAuthStateChange((event, session) => callback(event, session));
    return () => data.subscription.unsubscribe();
  }

  window.SmartMartAuth = Object.freeze({
    sendEmailOtp,
    verifyEmailOtp,
    getSession,
    getVerifiedUser,
    signOut,
    onAuthStateChange
  });
})();
