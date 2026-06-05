import { useState, useEffect } from 'react';
import { invoke } from '@tauri-apps/api/core';
import { listen } from '@tauri-apps/api/event';

export function useAuth() {
  const [authState, setAuthState] = useState({ type: 'Unknown' });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  useEffect(() => {
    // Load initial state
    invoke('cmd_check_initial_auth').then(setAuthState).catch(() => {});

    // Listen for auth state changes from backend
    const unlisten = listen('auth-state-changed', (event) => {
      setAuthState(event.payload);
    });

    return () => { unlisten.then(fn => fn()); };
  }, []);

  const signIn = async () => {
    setLoading(true);
    setError(null);
    try {
      const state = await invoke('cmd_sign_in');
      setAuthState(state);
    } catch (e) {
      setError(e?.toString() ?? 'Sign-in failed');
    } finally {
      setLoading(false);
    }
  };

  const signOut = async () => {
    setLoading(true);
    try {
      const state = await invoke('cmd_sign_out');
      setAuthState(state);
    } catch (e) {
      setError(e?.toString() ?? 'Sign-out failed');
    } finally {
      setLoading(false);
    }
  };

  const isSignedIn = authState?.type === 'SignedIn';
  const email = isSignedIn ? authState?.data?.email : null;

  return { authState, isSignedIn, email, loading, error, signIn, signOut };
}
