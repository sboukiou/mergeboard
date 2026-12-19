import { useEffect, useState } from 'react';
import Alert from '@mui/material/Alert';
import CircularProgress from '@mui/material/CircularProgress';

type HealthResponse = {
  status: 'ok' | 'error';
  details: Record<string, { status: 'up' | 'down' }>;
};

type State =
  | { kind: 'loading' }
  | { kind: 'loaded'; health: HealthResponse }
  | { kind: 'unreachable' };

export function HealthStatus() {
  const [state, setState] = useState<State>({ kind: 'loading' });

  useEffect(() => {
    fetch('/api/health')
      .then((res) => res.json() as Promise<HealthResponse>)
      .then((health) => setState({ kind: 'loaded', health }))
      .catch(() => setState({ kind: 'unreachable' }));
  }, []);

  if (state.kind === 'loading') return <CircularProgress size={24} />;

  if (state.kind === 'unreachable') {
    return <Alert severity="error">API unreachable</Alert>;
  }

  const database = state.health.details.database?.status ?? 'down';
  return (
    <Alert severity={state.health.status === 'ok' ? 'success' : 'warning'}>
      API: up · Database: {database}
    </Alert>
  );
}
